const { AppError } = require('./errors');

function parseRupiah(input) {
  if (typeof input === 'number') {
    if (!Number.isInteger(input) || input < 0) {
      throw new AppError(400, 'INVALID_AMOUNT', 'Nominal rupiah harus bilangan bulat non-negatif.');
    }
    return input;
  }

  if (typeof input !== 'string') {
    throw new AppError(400, 'INVALID_AMOUNT', 'Format nominal rupiah tidak valid.');
  }

  const trimmed = input.trim();
  if (!trimmed) {
    throw new AppError(400, 'INVALID_AMOUNT', 'Nominal rupiah wajib diisi.');
  }

  const withoutPrefix = trimmed.replace(/^rp\.?\s*/i, '').replace(/\./g, '');
  if (!/^\d+$/.test(withoutPrefix)) {
    throw new AppError(400, 'INVALID_AMOUNT', `Nominal rupiah tidak valid: ${input}`);
  }

  const parsed = Number(withoutPrefix);
  if (!Number.isSafeInteger(parsed) || parsed < 0) {
    throw new AppError(400, 'INVALID_AMOUNT', 'Nominal rupiah melebihi batas aman.');
  }
  return parsed;
}

function roundDecimalQty(input) {
  const normalized = typeof input === 'string' ? input.trim().replace(',', '.') : input;
  const num = Number(normalized);
  if (!Number.isFinite(num) || num < 0) {
    throw new AppError(400, 'INVALID_QTY', 'Jumlah barang tidak valid.');
  }
  return Math.round(num * 1000) / 1000;
}

function computeDiscount(baseAmount, discountType, discountValue) {
  if (!discountType || !discountValue || baseAmount <= 0) return 0;
  const val = Number(discountValue);
  if (!Number.isFinite(val) || val <= 0) return 0;
  if (discountType === 'percent') {
    const clampedPct = Math.min(100, Math.max(0, val));
    return Math.min(baseAmount, Math.round((baseAmount * clampedPct) / 100));
  }
  if (discountType === 'nominal') {
    return Math.min(baseAmount, Math.round(val));
  }
  throw new AppError(400, 'INVALID_DISCOUNT_TYPE', 'Tipe diskon harus nominal atau percent.');
}

function roundToNearest(amount, unit) {
  if (!unit || unit <= 0) return amount;
  return Math.round(amount / unit) * unit;
}

function calculateBillTotals(orderInput, settings = {}) {
  const items = Array.isArray(orderInput.items) ? orderInput.items : [];
  let subtotal = 0;
  let itemDiscountTotal = 0;
  let totalCostAmount = 0;

  const calculatedItems = items.map((item) => {
    const qty = roundDecimalQty(item.qty);
    const unitPrice = Math.round(Number(item.unitPrice || 0));
    const unitCostPrice = Math.round(Number(item.unitCostPrice || 0));
    const options = Array.isArray(item.options) ? item.options : [];
    const optionsExtraPrice = options.reduce((acc, opt) => acc + Math.round(Number(opt.extraPrice || 0)), 0);
    const optionsExtraCost = options.reduce((acc, opt) => acc + Math.round(Number(opt.extraCostPrice || 0)), 0);

    const grossLine = Math.round(qty * (unitPrice + optionsExtraPrice));
    const lineDiscount = computeDiscount(grossLine, item.discountType, item.discountValue);
    const lineTotal = Math.max(0, grossLine - lineDiscount);
    const lineCostTotal = Math.round(qty * (unitCostPrice + optionsExtraCost));

    subtotal += lineTotal;
    itemDiscountTotal += lineDiscount;
    totalCostAmount += lineCostTotal;

    return {
      ...item,
      qty,
      unitPrice,
      unitCostPrice,
      discountAmount: lineDiscount,
      lineTotal,
      lineCostTotal
    };
  });

  const discountAmount = computeDiscount(subtotal, orderInput.discountType, orderInput.discountValue);
  const afterDiscount = Math.max(0, subtotal - discountAmount);

  const taxEnabled = Boolean(settings.taxEnabled);
  const taxRate = Number(settings.taxRate || 0);
  const taxInclusive = Boolean(settings.taxInclusive);
  const serviceEnabled = Boolean(settings.serviceEnabled);
  const serviceRate = Number(settings.serviceRate || 0);
  const roundingUnit = Number(settings.roundingUnit || 0);

  let serviceAmount = 0;
  let taxAmount = 0;
  let preRoundTotal = afterDiscount;
  let netSales = afterDiscount;

  if (taxEnabled && taxInclusive) {
    if (serviceEnabled && serviceRate > 0) {
      const baseExclTax = Math.round(afterDiscount / (1 + taxRate / 100));
      serviceAmount = Math.round((baseExclTax * serviceRate) / 100);
      taxAmount = Math.round(((baseExclTax + serviceAmount) * taxRate) / 100);
      preRoundTotal = baseExclTax + serviceAmount + taxAmount;
      netSales = baseExclTax;
    } else {
      const baseExclTax = Math.round(afterDiscount / (1 + taxRate / 100));
      taxAmount = afterDiscount - baseExclTax;
      preRoundTotal = afterDiscount;
      netSales = baseExclTax;
    }
  } else {
    serviceAmount = serviceEnabled ? Math.round((afterDiscount * serviceRate) / 100) : 0;
    const taxBase = afterDiscount + serviceAmount;
    taxAmount = taxEnabled ? Math.round((taxBase * taxRate) / 100) : 0;
    preRoundTotal = taxBase + taxAmount;
    netSales = afterDiscount;
  }

  const totalAmount = roundToNearest(preRoundTotal, roundingUnit);
  const roundingAmount = totalAmount - preRoundTotal;
  const dpDeduction = Math.max(0, Math.round(Number(orderInput.dpDeduction || 0)));
  const amountDue = Math.max(0, totalAmount - dpDeduction);

  return {
    calculatedItems,
    subtotal,
    itemDiscountTotal,
    discountAmount,
    serviceAmount,
    taxAmount,
    taxInclusive,
    roundingAmount,
    totalAmount,
    dpDeduction,
    amountDue,
    netSales,
    totalCostAmount
  };
}

module.exports = {
  parseRupiah,
  roundDecimalQty,
  computeDiscount,
  calculateBillTotals
};
