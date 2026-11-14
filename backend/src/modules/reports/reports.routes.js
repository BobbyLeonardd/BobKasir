const express = require('express');
const { AppError, asyncHandler } = require('../../lib/errors');
const { formatStoreDateKey, getPeriodRanges, toStoreHourBucket, toStoreLocalDate } = require('../../lib/timezone');
const { requireRole } = require('../../middleware/rbac');

function getOrderTimestamp(order) {
  return new Date(order.completedAt || order.createdAt);
}

function getCancelledTimestamp(order) {
  return new Date(order.cancelledAt || order.createdAt);
}

function summarizeOrders(orders, includeCost) {
  let grossSales = 0;
  let netSales = 0;
  let totalCost = 0;
  let discountTotal = 0;
  let taxTotal = 0;
  let serviceTotal = 0;

  for (const ord of orders) {
    const activeItems = (ord.items || []).filter((i) => !i.isVoided);
    const itemDiscounts = activeItems.reduce((sum, i) => sum + Number(i.discountAmount || 0), 0);
    grossSales += Number(ord.totalAmount || 0);
    discountTotal += Number(ord.discountAmount || 0) + itemDiscounts;
    taxTotal += Number(ord.taxAmount || 0);
    serviceTotal += Number(ord.serviceAmount || 0);
    const ordNet =
      Number(ord.totalAmount || 0) -
      Number(ord.roundingAmount || 0) -
      Number(ord.serviceAmount || 0) -
      Number(ord.taxAmount || 0);
    netSales += ordNet;
    totalCost += Number(ord.totalCostAmount || 0);
  }

  const txCount = orders.length;
  const avgBasket = txCount > 0 ? Math.round(grossSales / txCount) : 0;

  const summary = {
    grossSales,
    netSales,
    txCount,
    avgBasket,
    discountTotal,
    taxTotal,
    serviceTotal
  };

  if (includeCost) {
    summary.totalCost = totalCost;
    summary.grossProfit = netSales - totalCost;
    summary.netProfit = netSales - totalCost;
  }

  return summary;
}

function createReportsRouter({ prisma, clock = () => new Date(), authMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware, requireRole('owner', 'manager'));

  const handleDashboard = asyncHandler(async (req, res) => {
    const period = ['daily', 'weekly', 'monthly', 'yearly'].includes(req.query.period)
      ? req.query.period
      : 'daily';
    let referenceDate = clock();
    if (req.query.date !== undefined) {
      referenceDate = new Date(String(req.query.date));
      if (Number.isNaN(referenceDate.getTime())) {
        throw new AppError(400, 'INVALID_DATE', 'Format parameter tanggal tidak valid.');
      }
    }

    const settings = await prisma.storeSettings.findUnique({ where: { storeId: req.auth.storeId } });
    const timezone = (settings && settings.timezone) || 'Asia/Jakarta';
    const lowStockThreshold = Number(settings ? settings.lowStockThreshold : 5);
    const { startUtc, endUtc, prevStartUtc, prevEndUtc } = getPeriodRanges(period, referenceDate, timezone);

    const [ordersInRange, products, shifts] = await Promise.all([
      prisma.order.findMany({
        where: {
          storeId: req.auth.storeId,
          status: { in: ['completed', 'cancelled'] },
          OR: [
            { completedAt: { gte: prevStartUtc, lte: endUtc } },
            { completedAt: null, createdAt: { gte: prevStartUtc, lte: endUtc } },
            { status: 'cancelled', cancelledAt: { gte: startUtc, lte: endUtc } }
          ]
        },
        include: {
          items: { include: { options: true } },
          payments: true,
          cashier: { select: { id: true, name: true } }
        }
      }),
      prisma.product.findMany({
        where: { storeId: req.auth.storeId, deletedAt: null },
        include: { category: true }
      }),
      prisma.shift.findMany({
        where: { storeId: req.auth.storeId },
        include: { user: { select: { id: true, name: true } } }
      })
    ]);

    const currentOrders = [];
    const previousOrders = [];
    const cancelledOrders = [];
    for (const o of ordersInRange) {
      if (o.status === 'cancelled') {
        const ct = getCancelledTimestamp(o).getTime();
        if (ct >= startUtc.getTime() && ct <= endUtc.getTime()) cancelledOrders.push(o);
        continue;
      }
      if (o.status !== 'completed') continue;
      const t = getOrderTimestamp(o).getTime();
      if (t >= startUtc.getTime() && t <= endUtc.getTime()) {
        currentOrders.push(o);
      } else if (t >= prevStartUtc.getTime() && t <= prevEndUtc.getTime()) {
        previousOrders.push(o);
      }
    }

    const includeCost = req.auth.role === 'owner';
    const cancelledCount = cancelledOrders.length;
    const cancelledAmount = cancelledOrders.reduce((sum, o) => sum + Number(o.totalAmount || 0), 0);
    const summary = {
      ...summarizeOrders(currentOrders, includeCost),
      cancelledCount,
      cancelledAmount
    };
    const previous = summarizeOrders(previousOrders, includeCost);

    const deltaPercent =
      previous.grossSales > 0
        ? Math.round(((summary.grossSales - previous.grossSales) / previous.grossSales) * 1000) / 10
        : summary.grossSales > 0
          ? 100
          : 0;

    const productById = new Map(products.map((p) => [p.id, p]));
    const shiftById = new Map(shifts.map((s) => [s.id, s]));
    const hourlyMap = Array.from({ length: 24 }, (_, hour) => ({ hour, grossSales: 0, txCount: 0 }));
    const seriesMap = new Map();
    const productMap = new Map();
    const variantMap = new Map();
    const categoryMap = new Map();
    const paymentMap = new Map();
    const cashierMap = new Map();
    const orderTypeMap = new Map();
    const shiftMap = new Map();

    for (const ord of currentOrders) {
      const ts = getOrderTimestamp(ord);
      const hour = toStoreHourBucket(ts, timezone);
      hourlyMap[hour].grossSales += Number(ord.totalAmount || 0);
      hourlyMap[hour].txCount += 1;

      if (period !== 'daily') {
        const bucketKey =
          period === 'yearly'
            ? `${toStoreLocalDate(ts, timezone).getUTCFullYear()}-${String(toStoreLocalDate(ts, timezone).getUTCMonth() + 1).padStart(2, '0')}`
            : formatStoreDateKey(ts, timezone);
        const sPrev = seriesMap.get(bucketKey) || { bucket: bucketKey, grossSales: 0, txCount: 0 };
        sPrev.grossSales += Number(ord.totalAmount || 0);
        sPrev.txCount += 1;
        seriesMap.set(bucketKey, sPrev);
      }

      const cKey = ord.cashierId;
      const cPrev = cashierMap.get(cKey) || {
        cashierId: cKey,
        name: ord.cashier ? ord.cashier.name : 'Kasir',
        grossSales: 0,
        txCount: 0
      };
      cPrev.grossSales += Number(ord.totalAmount || 0);
      cPrev.txCount += 1;
      cashierMap.set(cKey, cPrev);

      const otKey = ord.orderType || 'reguler';
      const otPrev = orderTypeMap.get(otKey) || { orderType: otKey, grossSales: 0, txCount: 0 };
      otPrev.grossSales += Number(ord.totalAmount || 0);
      otPrev.txCount += 1;
      orderTypeMap.set(otKey, otPrev);

      const sKey = ord.shiftId || 'unassigned';
      const shiftMeta = ord.shiftId ? shiftById.get(ord.shiftId) : null;
      const shPrev = shiftMap.get(sKey) || {
        shiftId: ord.shiftId || null,
        cashierName: shiftMeta && shiftMeta.user ? shiftMeta.user.name : 'Tanpa Shift',
        openedAt: shiftMeta ? shiftMeta.openedAt : null,
        closedAt: shiftMeta ? shiftMeta.closedAt : null,
        grossSales: 0,
        txCount: 0
      };
      shPrev.grossSales += Number(ord.totalAmount || 0);
      shPrev.txCount += 1;
      shiftMap.set(sKey, shPrev);

      for (const p of ord.payments || []) {
        const pmPrev = paymentMap.get(p.method) || { method: p.method, amount: 0, count: 0 };
        pmPrev.amount += Number(p.amount || 0);
        pmPrev.count += 1;
        paymentMap.set(p.method, pmPrev);
      }

      for (const item of ord.items || []) {
        if (item.isVoided) continue;
        const pKey = item.productId || item.productName;
        const pPrev = productMap.get(pKey) || {
          productId: item.productId,
          name: item.productName,
          qty: 0,
          revenue: 0
        };
        pPrev.qty = Math.round((pPrev.qty + Number(item.qty || 0)) * 1000) / 1000;
        pPrev.revenue += Number(item.lineTotal || 0);
        productMap.set(pKey, pPrev);

        const prod = item.productId ? productById.get(item.productId) : null;
        const catId = prod ? prod.categoryId || null : null;
        const catName = prod && prod.category ? prod.category.name : 'Tanpa Kategori';
        const catKey = catId || 'uncategorized';
        const catPrev = categoryMap.get(catKey) || { categoryId: catId, name: catName, qty: 0, revenue: 0 };
        catPrev.qty = Math.round((catPrev.qty + Number(item.qty || 0)) * 1000) / 1000;
        catPrev.revenue += Number(item.lineTotal || 0);
        categoryMap.set(catKey, catPrev);

        for (const opt of item.options || []) {
          const vKey = `${opt.variantGroupName}::${opt.variantOptionName}`;
          const vPrev = variantMap.get(vKey) || {
            groupName: opt.variantGroupName,
            optionName: opt.variantOptionName,
            qty: 0,
            extraRevenue: 0
          };
          vPrev.qty = Math.round((vPrev.qty + Number(item.qty || 0)) * 1000) / 1000;
          vPrev.extraRevenue += Math.round(Number(opt.extraPrice || 0) * Number(item.qty || 0));
          variantMap.set(vKey, vPrev);
        }
      }
    }

    const topProducts = [...productMap.values()].sort((a, b) => b.revenue - a.revenue).slice(0, 10);
    const topVariants = [...variantMap.values()].sort((a, b) => b.qty - a.qty).slice(0, 10);
    const timeSeries =
      period === 'daily'
        ? hourlyMap
        : [...seriesMap.values()].sort((a, b) => a.bucket.localeCompare(b.bucket));
    const lowStockProducts = products
      .filter((p) => p.trackStock && Number(p.stockQty ?? 0) <= lowStockThreshold)
      .sort((a, b) => Number(a.stockQty ?? 0) - Number(b.stockQty ?? 0))
      .map((p) => ({
        id: p.id,
        name: p.name,
        unit: p.unit,
        stockQty: Number(p.stockQty ?? 0)
      }));

    res.status(200).json({
      period,
      timezone,
      range: {
        startUtc: startUtc.toISOString(),
        endUtc: endUtc.toISOString(),
        prevStartUtc: prevStartUtc.toISOString(),
        prevEndUtc: prevEndUtc.toISOString()
      },
      summary,
      comparison: {
        previousGrossSales: previous.grossSales,
        previousNetSales: previous.netSales,
        deltaPercent
      },
      hourlyChart: hourlyMap,
      timeSeries,
      topProducts,
      topVariants,
      byCategory: [...categoryMap.values()].sort((a, b) => b.revenue - a.revenue),
      byShift: [...shiftMap.values()],
      lowStockProducts,
      paymentMethodBreakdown: [...paymentMap.values()],
      cashierBreakdown: [...cashierMap.values()],
      orderTypeBreakdown: [...orderTypeMap.values()]
    });
  });

  router.get('/dashboard', handleDashboard);
  router.get('/summary', handleDashboard);

  return router;
}

module.exports = { createReportsRouter };
