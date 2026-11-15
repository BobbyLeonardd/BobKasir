const { AppError } = require('../../lib/errors');
const { verifyApprovalToken } = require('../../lib/crypto');
const { calculateBillTotals, computeDiscount, roundDecimalQty } = require('../../lib/money');
const { formatStoreDateKey } = require('../../lib/timezone');
const { recordAuditLog } = require('../auth/auth.service');

const ORDER_INCLUDE = {
  items: { include: { options: true } },
  payments: { orderBy: { partIndex: 'asc' } },
  cancelRequests: { orderBy: { createdAt: 'desc' } },
  printLogs: { orderBy: { createdAt: 'desc' } }
};

function formatOrder(order, role) {
  if (!order) return null;
  const remainingDue = Math.max(0, Number(order.totalAmount || 0) - Number(order.dpDeduction || 0) - Number(order.paidAmount || 0));
  const out = { ...order, remainingDue };
  if (role !== 'owner') delete out.totalCostAmount;
  if (Array.isArray(out.items)) {
    out.items = out.items.map((item) => {
      const i = { ...item, qty: Number(item.qty) };
      if (role !== 'owner') {
        delete i.unitCostPrice;
        delete i.lineCostTotal;
      }
      if (Array.isArray(i.options)) {
        i.options = i.options.map((opt) => {
          const o = { ...opt };
          if (role !== 'owner') delete o.extraCostPrice;
          return o;
        });
      }
      return i;
    });
  }
  return out;
}

async function getOpenShiftForDevice(tx, { storeId, deviceId }) {
  return tx.shift.findFirst({
    where: { storeId, deviceId, status: 'open' },
    orderBy: { openedAt: 'desc' }
  });
}

async function computeShiftExpectedCash(tx, shift) {
  const cashPayments = await tx.orderPayment.findMany({
    where: { storeId: shift.storeId, shiftId: shift.id, method: 'cash' }
  });
  const cashSales = cashPayments.reduce((sum, p) => sum + Number(p.amount || 0), 0);

  const movements = await tx.cashMovement.findMany({
    where: { storeId: shift.storeId, shiftId: shift.id }
  });
  let cashIn = 0;
  let cashOut = 0;
  let cashRefund = 0;
  for (const m of movements) {
    if (m.type === 'cash_in') cashIn += Number(m.amount || 0);
    else if (m.type === 'cash_out') cashOut += Number(m.amount || 0);
    else if (m.type === 'cash_refund') cashRefund += Number(m.amount || 0);
  }

  const expectedCash = Number(shift.openingCash || 0) + cashSales + cashIn - cashOut - cashRefund;
  return { cashSales, cashIn, cashOut, cashRefund, expectedCash };
}

async function notifyStoreSupervisors({ prisma, fcm, storeId, title, body, data = {} }) {
  if (!fcm) return;
  const supervisors = await prisma.user.findMany({
    where: { storeId, status: 'active', role: { in: ['owner', 'manager'] } }
  });
  const supervisorIds = supervisors.map((u) => u.id);
  const devices = await prisma.device.findMany({
    where: { storeId, revokedAt: null, userId: { in: supervisorIds } }
  });
  const tokens = devices.map((d) => d.fcmToken).filter(Boolean);
  await fcm.sendToTokens(tokens, { title, body }, data);
}

async function generateReceiptNumber(tx, { storeId, deviceCode, timezone, now }) {
  const ymd = formatStoreDateKey(now, timezone || 'Asia/Jakarta');
  const ddmmyy = `${ymd.slice(8, 10)}${ymd.slice(5, 7)}${ymd.slice(2, 4)}`;
  const prefix = `POS-${ddmmyy}-${deviceCode || 'A'}-`;
  const existing = await tx.order.findMany({
    where: { storeId, receiptNumber: { startsWith: prefix } }
  });
  let maxSeq = 0;
  for (const row of existing) {
    const seq = Number(row.receiptNumber.slice(prefix.length));
    if (Number.isInteger(seq) && seq > maxSeq) maxSeq = seq;
  }
  return `${prefix}${String(maxSeq + 1).padStart(4, '0')}`;
}

function assertSupervisorApproval({ user, approvalToken, expectedAction, storeId, cfg }) {
  if (user.role === 'owner' || user.role === 'manager') {
    return { approverId: user.id };
  }
  if (!approvalToken) {
    throw new AppError(403, 'SUPERVISOR_APPROVAL_REQUIRED', 'Tindakan ini membutuhkan PIN Owner atau Manager.');
  }
  let payload;
  try {
    payload = verifyApprovalToken(approvalToken, cfg);
  } catch {
    throw new AppError(403, 'INVALID_APPROVAL_TOKEN', 'Token persetujuan atasan tidak valid atau kedaluwarsa.');
  }
  if (payload.storeId !== storeId || (expectedAction && payload.action !== expectedAction)) {
    throw new AppError(403, 'INVALID_APPROVAL_TOKEN', 'Token persetujuan tidak cocok dengan aksi ini.');
  }
  return { approverId: payload.approverId };
}

async function resolveItemSnapshot(tx, { storeId, inputItem }) {
  const product = await tx.product.findFirst({
    where: { id: inputItem.productId, storeId, deletedAt: null },
    include: {
      variantGroups: {
        include: {
          variantGroup: { include: { options: true } }
        }
      }
    }
  });
  if (!product) {
    throw new AppError(404, 'PRODUCT_NOT_FOUND', `Produk tidak ditemukan: ${inputItem.productId}`);
  }

  const qty = roundDecimalQty(inputItem.qty);
  if (qty <= 0) throw new AppError(400, 'INVALID_QTY', 'Jumlah item harus lebih dari nol.');
  if (!product.allowDecimalQty && Math.abs(qty - Math.round(qty)) > 1e-6) {
    throw new AppError(400, 'DECIMAL_QTY_NOT_ALLOWED', `${product.name} tidak mengizinkan kuantitas desimal.`);
  }

  const selectedIds = new Set(inputItem.selectedOptionIds || []);
  const optionsSnapshot = [];

  for (const link of product.variantGroups || []) {
    const grp = link.variantGroup;
    if (!grp) continue;
    const chosen = (grp.options || []).filter((o) => selectedIds.has(o.id) && o.isAvailable);
    if (grp.isRequired && chosen.length === 0) {
      throw new AppError(400, 'VARIANT_REQUIRED', `Varian wajib '${grp.name}' pada ${product.name} belum dipilih.`);
    }
    if (grp.selectionType === 'single' && chosen.length > 1) {
      throw new AppError(400, 'VARIANT_SINGLE_ONLY', `Grup varian '${grp.name}' hanya boleh memilih 1 opsi.`);
    }
    for (const opt of chosen) {
      optionsSnapshot.push({
        variantGroupName: grp.name,
        variantOptionName: opt.name,
        extraPrice: Number(opt.extraPrice || 0),
        extraCostPrice: Number(opt.extraCostPrice || 0)
      });
    }
  }

  const unitPrice = product.isOpenPrice
    ? Math.round(Number(inputItem.unitPrice ?? product.sellPrice ?? 0))
    : Number(product.sellPrice);

  return {
    id: inputItem.id || null,
    product,
    qty,
    unitPrice,
    unitCostPrice: Number(product.costPrice || 0),
    discountType: inputItem.discountType || null,
    discountValue: Math.round(Number(inputItem.discountValue || 0)),
    notes: inputItem.notes || null,
    options: optionsSnapshot
  };
}

function checkDiscountGuard({ user, calculatedItems, subtotal, discountAmount, approvalToken, storeId, settings, cfg }) {
  if (user.role !== 'kasir') return;
  const maxPct = Number(settings ? settings.cashierMaxDiscountPct : 10);
  const orderPct = subtotal > 0 ? (discountAmount / subtotal) * 100 : 0;
  let exceeds = orderPct > maxPct + 0.001;
  for (const item of calculatedItems) {
    const gross = Number(item.lineTotal) + Number(item.discountAmount);
    const pct = gross > 0 ? (Number(item.discountAmount) / gross) * 100 : 0;
    if (pct > maxPct + 0.001) exceeds = true;
  }
  if (exceeds) {
    assertSupervisorApproval({ user, approvalToken, expectedAction: 'discount_override', storeId, cfg });
  }
}

async function applyOrderPayments({ tx, storeId, order, payments, cashierId, deviceId, now }) {
  const existingPayments = await tx.orderPayment.findMany({ where: { orderId: order.id } });
  let nextPartIndex = existingPayments.length + 1;
  let runningPaid = Number(order.paidAmount || 0);
  const recorded = [];

  for (const pay of payments) {
    const remainingDue = Math.max(0, Number(order.totalAmount) - Number(order.dpDeduction || 0) - runningPaid);
    if (remainingDue <= 0) {
      throw new AppError(400, 'ORDER_ALREADY_PAID', 'Pesanan sudah lunas.');
    }

    let shiftId = null;
    if (pay.method === 'cash') {
      const openShift = await getOpenShiftForDevice(tx, { storeId, deviceId });
      if (!openShift) {
        throw new AppError(400, 'SHIFT_REQUIRED', 'Buka shift kasir sebelum menerima pembayaran tunai.');
      }
      shiftId = openShift.id;
    }

    let appliedAmount = pay.amount;
    let receivedAmount = pay.receivedAmount ?? null;
    let changeAmount = 0;

    if (pay.method === 'cash') {
      receivedAmount = receivedAmount ?? pay.amount;
      appliedAmount = Math.min(pay.amount, remainingDue);
      if (receivedAmount < appliedAmount) {
        throw new AppError(400, 'INSUFFICIENT_CASH_RECEIVED', 'Uang tunai diterima kurang dari nominal tagihan.');
      }
      changeAmount = Math.max(0, receivedAmount - appliedAmount);
    } else if (appliedAmount > remainingDue) {
      throw new AppError(400, 'OVERPAYMENT_NOT_ALLOWED', 'Nominal pembayaran non-tunai melebihi sisa tagihan.');
    }

    const row = await tx.orderPayment.create({
      data: {
        storeId,
        orderId: order.id,
        shiftId,
        cashierId,
        partIndex: nextPartIndex,
        splitLabel: pay.splitLabel || null,
        method: pay.method,
        amount: appliedAmount,
        receivedAmount,
        changeAmount,
        referenceNumber: pay.referenceNumber || null,
        paidAt: now
      }
    });
    nextPartIndex += 1;
    runningPaid += appliedAmount;
    recorded.push(row);
  }

  const finalRemaining = Math.max(0, Number(order.totalAmount) - Number(order.dpDeduction || 0) - runningPaid);
  const completed = finalRemaining === 0;
  const updatedOrder = await tx.order.update({
    where: { id: order.id },
    data: {
      paidAmount: runningPaid,
      status: completed ? 'completed' : 'open',
      completedAt: completed ? order.completedAt || now : null,
      updatedAt: now
    }
  });

  return { order: updatedOrder, payments: recorded };
}

async function deductStockForItem(tx, { storeId, orderId, userId, product, qty, reason, now, stockMap, lowThreshold = 5 }) {
  if (!product || !product.trackStock) return null;
  const prevStock = stockMap && stockMap.has(product.id) ? stockMap.get(product.id) : Number(product.stockQty);
  const nextStock = Math.round((prevStock - qty) * 1000) / 1000;
  if (stockMap) stockMap.set(product.id, nextStock);

  await tx.product.update({
    where: { id: product.id },
    data: { stockQty: nextStock, updatedAt: now }
  });
  await tx.stockMovement.create({
    data: {
      storeId,
      productId: product.id,
      userId,
      orderId,
      type: 'sale',
      deltaQty: -qty,
      balanceAfter: nextStock,
      reason,
      createdAt: now
    }
  });
  if (nextStock <= lowThreshold) {
    return {
      code: nextStock < 0 ? 'NEGATIVE_STOCK' : 'LOW_STOCK',
      productId: product.id,
      productName: product.name,
      stockQty: nextStock
    };
  }
  return null;
}

async function createOrderWithTx({ tx, storeId, user, deviceId, deviceCode, settings, cfg, now, payload }) {
  const snapshots = [];
  for (const inputItem of payload.items) {
    snapshots.push(await resolveItemSnapshot(tx, { storeId, inputItem }));
  }

  const totals = calculateBillTotals(
    {
      items: snapshots.map((s) => ({
        qty: s.qty,
        unitPrice: s.unitPrice,
        unitCostPrice: s.unitCostPrice,
        discountType: s.discountType,
        discountValue: s.discountValue,
        options: s.options
      })),
      discountType: payload.discountType || null,
      discountValue: payload.discountValue || 0,
      dpDeduction: payload.dpDeduction || 0
    },
    settings
  );

  checkDiscountGuard({
    user,
    calculatedItems: totals.calculatedItems,
    subtotal: totals.subtotal,
    discountAmount: totals.discountAmount,
    approvalToken: payload.approvalToken,
    storeId,
    settings,
    cfg
  });

  const openShift = await getOpenShiftForDevice(tx, { storeId, deviceId });
  const receiptNumber = payload.receiptNumber || (await generateReceiptNumber(tx, {
    storeId,
    deviceCode,
    timezone: settings ? settings.timezone : 'Asia/Jakarta',
    now
  }));

  const isSavedOpenBill = Boolean(payload.saveAsOpenBill || !payload.payments || payload.payments.length === 0);
  let order = await tx.order.create({
    data: {
      ...(payload.id ? { id: payload.id } : {}),
      storeId,
      shiftId: openShift ? openShift.id : null,
      cashierId: user.id,
      deviceId,
      reservationId: payload.reservationId || null,
      receiptNumber,
      status: 'open',
      orderType: payload.orderType || null,
      tableNumber: payload.tableNumber || null,
      customerName: payload.customerName || null,
      notes: payload.notes || null,
      isSavedOpenBill,
      subtotal: totals.subtotal,
      discountType: payload.discountType || null,
      discountValue: Math.round(Number(payload.discountValue || 0)),
      discountAmount: totals.discountAmount,
      dpDeduction: totals.dpDeduction,
      serviceAmount: totals.serviceAmount,
      taxAmount: totals.taxAmount,
      taxInclusive: totals.taxInclusive,
      roundingAmount: totals.roundingAmount,
      totalAmount: totals.totalAmount,
      paidAmount: 0,
      totalCostAmount: totals.totalCostAmount,
      createdAt: payload.createdAt ? new Date(payload.createdAt) : now
    }
  });

  const warnings = [];
  const lowThreshold = Number(settings ? settings.lowStockThreshold : 5);
  const stockMap = new Map();

  for (let i = 0; i < snapshots.length; i += 1) {
    const snap = snapshots[i];
    const calc = totals.calculatedItems[i];
    const createdItem = await tx.orderItem.create({
      data: {
        ...(snap.id ? { id: snap.id } : {}),
        storeId,
        orderId: order.id,
        productId: snap.product.id,
        productName: snap.product.name,
        unit: snap.product.unit,
        qty: calc.qty,
        unitPrice: calc.unitPrice,
        unitCostPrice: calc.unitCostPrice,
        discountType: snap.discountType,
        discountValue: snap.discountValue,
        discountAmount: calc.discountAmount,
        lineTotal: calc.lineTotal,
        lineCostTotal: calc.lineCostTotal,
        notes: snap.notes,
        isVoided: false
      }
    });

    for (const opt of snap.options) {
      await tx.orderItemOption.create({
        data: {
          storeId,
          orderItemId: createdItem.id,
          ...opt
        }
      });
    }

    const warning = await deductStockForItem(tx, {
      storeId,
      orderId: order.id,
      userId: user.id,
      product: snap.product,
      qty: calc.qty,
      reason: `Penjualan ${receiptNumber}`,
      now,
      stockMap,
      lowThreshold
    });
    if (warning) warnings.push(warning);
  }

  let paymentsRecorded = [];
  if (payload.payments && payload.payments.length > 0) {
    const payRes = await applyOrderPayments({
      tx,
      storeId,
      order,
      payments: payload.payments,
      cashierId: user.id,
      deviceId,
      now
    });
    order = payRes.order;
    paymentsRecorded = payRes.payments;
  }

  return { order, payments: paymentsRecorded, warnings };
}

async function recalculateOrderFromActiveItems(tx, { orderId, settings, now }) {
  const full = await tx.order.findUnique({ where: { id: orderId }, include: ORDER_INCLUDE });
  const activeItems = (full.items || []).filter((i) => !i.isVoided);

  const subtotal = activeItems.reduce((sum, i) => sum + Number(i.lineTotal || 0), 0);
  const totalCostAmount = activeItems.reduce((sum, i) => sum + Number(i.lineCostTotal || 0), 0);
  const discountAmount = computeDiscount(subtotal, full.discountType, full.discountValue);

  const totals = calculateBillTotals(
    {
      items: activeItems.map((i) => ({
        qty: Number(i.qty),
        unitPrice: i.unitPrice,
        unitCostPrice: i.unitCostPrice,
        discountType: i.discountType,
        discountValue: i.discountValue,
        options: i.options || []
      })),
      discountType: full.discountType,
      discountValue: full.discountValue,
      dpDeduction: full.dpDeduction
    },
    settings
  );

  const nextSubtotal = activeItems.length ? totals.subtotal : subtotal;
  const nextTotal = activeItems.length ? totals.totalAmount : 0;
  const completed =
    full.status !== 'cancelled' &&
    full.paidAmount > 0 &&
    full.paidAmount + full.dpDeduction >= nextTotal;

  return tx.order.update({
    where: { id: orderId },
    data: {
      subtotal: nextSubtotal,
      discountAmount: activeItems.length ? totals.discountAmount : discountAmount,
      serviceAmount: activeItems.length ? totals.serviceAmount : 0,
      taxAmount: activeItems.length ? totals.taxAmount : 0,
      roundingAmount: activeItems.length ? totals.roundingAmount : 0,
      totalAmount: nextTotal,
      totalCostAmount: activeItems.length ? totals.totalCostAmount : totalCostAmount,
      status: completed ? 'completed' : full.status === 'completed' ? 'completed' : 'open',
      completedAt: completed ? full.completedAt || now : full.completedAt,
      updatedAt: now
    },
    include: ORDER_INCLUDE
  });
}

async function cancelOrderWithTx({ tx, storeId, orderId, approverUser, deviceId, reason, now }) {
  const order = await tx.order.findFirst({
    where: { id: orderId, storeId },
    include: ORDER_INCLUDE
  });
  if (!order) throw new AppError(404, 'ORDER_NOT_FOUND', 'Pesanan tidak ditemukan.');
  if (order.status === 'cancelled') throw new AppError(400, 'ALREADY_CANCELLED', 'Pesanan sudah dibatalkan.');

  for (const item of order.items || []) {
    if (item.isVoided || !item.productId) continue;
    const product = await tx.product.findUnique({ where: { id: item.productId } });
    if (product && product.trackStock) {
      const nextStock = Math.round((Number(product.stockQty) + Number(item.qty)) * 1000) / 1000;
      await tx.product.update({
        where: { id: product.id },
        data: { stockQty: nextStock, updatedAt: now }
      });
      await tx.stockMovement.create({
        data: {
          storeId,
          productId: product.id,
          userId: approverUser.id,
          orderId: order.id,
          type: 'cancel_restore',
          deltaQty: Number(item.qty),
          balanceAfter: nextStock,
          reason: `Batal transaksi ${order.receiptNumber}: ${reason}`,
          createdAt: now
        }
      });
    }
  }

  let cashRefundAmount = (order.payments || [])
    .filter((p) => p.method === 'cash')
    .reduce((sum, p) => sum + Number(p.amount || 0), 0);

  let reservation = null;
  if (order.reservationId) {
    reservation = await tx.reservation.findUnique({ where: { id: order.reservationId } });
    if (reservation && reservation.dpPaymentMethod === 'cash' && Number(reservation.dpAmount || 0) > 0) {
      cashRefundAmount += Number(reservation.dpAmount);
    }
  }

  if (cashRefundAmount > 0) {
    let refundShiftId = null;
    const approverOpenShift = deviceId ? await getOpenShiftForDevice(tx, { storeId, deviceId }) : null;
    if (approverOpenShift) {
      refundShiftId = approverOpenShift.id;
    } else {
      const candidateShiftIds = [order.shiftId, reservation && reservation.dpShiftId].filter(Boolean);
      for (const sid of candidateShiftIds) {
        const s = await tx.shift.findUnique({ where: { id: sid } });
        if (s && s.status === 'open') {
          refundShiftId = s.id;
          break;
        }
      }
    }

    await tx.cashMovement.create({
      data: {
        storeId,
        shiftId: refundShiftId,
        userId: approverUser.id,
        orderId: order.id,
        type: 'cash_refund',
        amount: cashRefundAmount,
        reason: `Refund batal ${order.receiptNumber}: ${reason}`,
        createdAt: now
      }
    });
  }

  const updated = await tx.order.update({
    where: { id: order.id },
    data: { status: 'cancelled', cancelledAt: now, updatedAt: now },
    include: ORDER_INCLUDE
  });

  await recordAuditLog(tx, {
    storeId,
    userId: approverUser.id,
    deviceId,
    action: 'ORDER_CANCELLED',
    entityType: 'order',
    entityId: order.id,
    details: { reason, cashRefundAmount },
    now
  });

  return { order: updated, cashRefundAmount };
}

module.exports = {
  ORDER_INCLUDE,
  formatOrder,
  getOpenShiftForDevice,
  computeShiftExpectedCash,
  notifyStoreSupervisors,
  assertSupervisorApproval,
  checkDiscountGuard,
  deductStockForItem,
  resolveItemSnapshot,
  applyOrderPayments,
  createOrderWithTx,
  recalculateOrderFromActiveItems,
  cancelOrderWithTx
};
