const crypto = require('node:crypto');

const MODEL_META = {
  store: { table: 'stores', pk: 'id', uniques: [], cascades: [] },
  user: { table: 'users', pk: 'id', uniques: [['email'], ['googleSub']], cascades: [] },
  device: {
    table: 'devices',
    pk: 'id',
    uniques: [['storeId', 'deviceFingerprint'], ['storeId', 'deviceCode']],
    cascades: []
  },
  otpCode: { table: 'otp_codes', pk: 'id', uniques: [], cascades: [] },
  trialClaim: {
    table: 'trial_claims',
    pk: 'id',
    uniques: [['emailHash'], ['deviceFingerprintHash']],
    cascades: []
  },
  subscription: { table: 'subscriptions', pk: 'id', uniques: [['storeId']], cascades: [] },
  subscriptionPayment: {
    table: 'subscription_payments',
    pk: 'id',
    uniques: [['invoiceNumber']],
    cascades: []
  },
  category: { table: 'categories', pk: 'id', uniques: [], cascades: [] },
  variantGroup: { table: 'variant_groups', pk: 'id', uniques: [], cascades: [] },
  variantOption: { table: 'variant_options', pk: 'id', uniques: [], cascades: [] },
  product: { table: 'products', pk: 'id', uniques: [], cascades: [] },
  productVariantGroup: {
    table: 'product_variant_groups',
    pk: 'id',
    uniques: [['productId', 'variantGroupId']],
    cascades: []
  },
  stockMovement: { table: 'stock_movements', pk: 'id', uniques: [], cascades: [] },
  shift: { table: 'shifts', pk: 'id', uniques: [], cascades: [] },
  cashMovement: { table: 'cash_movements', pk: 'id', uniques: [], cascades: [] },
  reservation: { table: 'reservations', pk: 'id', uniques: [], cascades: [] },
  order: { table: 'orders', pk: 'id', uniques: [['storeId', 'receiptNumber']], cascades: [] },
  orderItem: { table: 'order_items', pk: 'id', uniques: [], cascades: [] },
  orderItemOption: { table: 'order_item_options', pk: 'id', uniques: [], cascades: [] },
  orderPayment: { table: 'order_payments', pk: 'id', uniques: [], cascades: [] },
  cancelRequest: { table: 'cancel_requests', pk: 'id', uniques: [], cascades: [] },
  storeSettings: { table: 'store_settings', pk: 'storeId', uniques: [['storeId']], cascades: [] },
  receiptSettings: { table: 'receipt_settings', pk: 'storeId', uniques: [['storeId']], cascades: [] },
  printLog: { table: 'print_logs', pk: 'id', uniques: [], cascades: [] },
  auditLog: { table: 'audit_logs', pk: 'id', uniques: [], cascades: [] },
  syncChange: {
    table: 'sync_changes',
    pk: 'seq',
    autoIncrement: true,
    uniques: [['storeId', 'mutationId']],
    cascades: []
  }
};

const RELATIONS = {
  store: {
    users: { model: 'user', type: 'many', fk: 'storeId', pk: 'id' },
    devices: { model: 'device', type: 'many', fk: 'storeId', pk: 'id' },
    subscription: { model: 'subscription', type: 'one', fk: 'storeId', pk: 'id' },
    storeSettings: { model: 'storeSettings', type: 'one', fk: 'storeId', pk: 'id' },
    receiptSettings: { model: 'receiptSettings', type: 'one', fk: 'storeId', pk: 'id' }
  },
  user: {
    store: { model: 'store', type: 'belongsTo', fk: 'storeId', pk: 'id' },
    devices: { model: 'device', type: 'many', fk: 'userId', pk: 'id' }
  },
  device: {
    store: { model: 'store', type: 'belongsTo', fk: 'storeId', pk: 'id' },
    user: { model: 'user', type: 'belongsTo', fk: 'userId', pk: 'id' }
  },
  subscription: {
    store: { model: 'store', type: 'belongsTo', fk: 'storeId', pk: 'id' }
  },
  variantGroup: {
    options: { model: 'variantOption', type: 'many', fk: 'groupId', pk: 'id' }
  },
  variantOption: {
    group: { model: 'variantGroup', type: 'belongsTo', fk: 'groupId', pk: 'id' }
  },
  product: {
    category: { model: 'category', type: 'belongsTo', fk: 'categoryId', pk: 'id' },
    variantGroups: { model: 'productVariantGroup', type: 'many', fk: 'productId', pk: 'id' }
  },
  productVariantGroup: {
    product: { model: 'product', type: 'belongsTo', fk: 'productId', pk: 'id' },
    variantGroup: { model: 'variantGroup', type: 'belongsTo', fk: 'variantGroupId', pk: 'id' }
  },
  shift: {
    user: { model: 'user', type: 'belongsTo', fk: 'userId', pk: 'id' },
    device: { model: 'device', type: 'belongsTo', fk: 'deviceId', pk: 'id' },
    cashMovements: { model: 'cashMovement', type: 'many', fk: 'shiftId', pk: 'id' }
  },
  order: {
    cashier: { model: 'user', type: 'belongsTo', fk: 'cashierId', pk: 'id' },
    device: { model: 'device', type: 'belongsTo', fk: 'deviceId', pk: 'id' },
    shift: { model: 'shift', type: 'belongsTo', fk: 'shiftId', pk: 'id' },
    items: { model: 'orderItem', type: 'many', fk: 'orderId', pk: 'id' },
    payments: { model: 'orderPayment', type: 'many', fk: 'orderId', pk: 'id' },
    cancelRequests: { model: 'cancelRequest', type: 'many', fk: 'orderId', pk: 'id' },
    printLogs: { model: 'printLog', type: 'many', fk: 'orderId', pk: 'id' }
  },
  orderItem: {
    options: { model: 'orderItemOption', type: 'many', fk: 'orderItemId', pk: 'id' },
    product: { model: 'product', type: 'belongsTo', fk: 'productId', pk: 'id' }
  },
  cancelRequest: {
    order: { model: 'order', type: 'belongsTo', fk: 'orderId', pk: 'id' },
    requestedBy: { model: 'user', type: 'belongsTo', fk: 'requestedById', pk: 'id' },
    approvedBy: { model: 'user', type: 'belongsTo', fk: 'approvedById', pk: 'id' }
  },
  auditLog: {
    user: { model: 'user', type: 'belongsTo', fk: 'userId', pk: 'id' },
    device: { model: 'device', type: 'belongsTo', fk: 'deviceId', pk: 'id' }
  }
};

function compareValues(a, b) {
  const va = a instanceof Date ? a.getTime() : Number.isFinite(Number(a)) && typeof a === 'number' ? a : a;
  const vb = b instanceof Date ? b.getTime() : Number.isFinite(Number(b)) && typeof b === 'number' ? b : b;
  if (va === vb) return 0;
  if (va === null || va === undefined) return -1;
  if (vb === null || vb === undefined) return 1;
  return va < vb ? -1 : 1;
}

function createInMemoryPrisma() {
  let state = {
    tables: Object.fromEntries(Object.keys(MODEL_META).map((m) => [m, []])),
    seqs: { syncChange: 0 }
  };

  function matchCondition(val, cond) {
    if (cond === undefined) return true;
    if (cond === null) return val === null || val === undefined;
    if (typeof cond !== 'object' || cond instanceof Date) {
      if (val instanceof Date && cond instanceof Date) return val.getTime() === cond.getTime();
      return val === cond;
    }

    const keys = Object.keys(cond);
    const ops = ['equals', 'in', 'notIn', 'not', 'lt', 'lte', 'gt', 'gte', 'contains', 'startsWith', 'mode'];
    if (!keys.some((k) => ops.includes(k))) {
      return val === cond;
    }

    const insensitive = cond.mode === 'insensitive';
    const norm = (x) => (insensitive && typeof x === 'string' ? x.toLowerCase() : x);

    if ('equals' in cond && norm(val) !== norm(cond.equals)) return false;
    if ('in' in cond && !cond.in.map(norm).includes(norm(val))) return false;
    if ('notIn' in cond && cond.notIn.map(norm).includes(norm(val))) return false;
    if ('not' in cond) {
      if (typeof cond.not === 'object' && cond.not !== null && !(cond.not instanceof Date)) {
        if (matchCondition(val, cond.not)) return false;
      } else if (val === cond.not || (cond.not === null && val === undefined)) {
        return false;
      }
    }
    if ('lt' in cond && !(compareValues(val, cond.lt) < 0)) return false;
    if ('lte' in cond && !(compareValues(val, cond.lte) <= 0)) return false;
    if ('gt' in cond && !(compareValues(val, cond.gt) > 0)) return false;
    if ('gte' in cond && !(compareValues(val, cond.gte) >= 0)) return false;
    if ('contains' in cond) {
      if (typeof val !== 'string') return false;
      if (!norm(val).includes(norm(cond.contains))) return false;
    }
    if ('startsWith' in cond) {
      if (typeof val !== 'string') return false;
      if (!norm(val).startsWith(norm(cond.startsWith))) return false;
    }
    return true;
  }

  function matchWhere(modelName, row, where) {
    if (!where) return true;
    const modelRels = RELATIONS[modelName] || {};

    for (const [key, val] of Object.entries(where)) {
      if (val === undefined) continue;
      if (key === 'AND') {
        const list = Array.isArray(val) ? val : [val];
        if (!list.every((sub) => matchWhere(modelName, row, sub))) return false;
        continue;
      }
      if (key === 'OR') {
        if (!val.some((sub) => matchWhere(modelName, row, sub))) return false;
        continue;
      }
      if (key === 'NOT') {
        const list = Array.isArray(val) ? val : [val];
        if (list.some((sub) => matchWhere(modelName, row, sub))) return false;
        continue;
      }
      if (modelRels[key]) {
        const rel = modelRels[key];
        const targetRows = state.tables[rel.model];
        if (rel.type === 'belongsTo') {
          const parent = targetRows.find((r) => r[rel.pk] === row[rel.fk]) || null;
          if (val === null && parent !== null) return false;
          if (val !== null && (!parent || !matchWhere(rel.model, parent, val))) return false;
        }
        continue;
      }

      // Compound unique keys e.g. storeId_deviceFingerprint
      if (key.includes('_') && !(key in row) && typeof val === 'object' && val !== null) {
        const parts = key.split('_');
        if (parts.every((p) => p in val)) {
          if (!parts.every((p) => matchCondition(row[p], val[p]))) return false;
          continue;
        }
      }

      if (!matchCondition(row[key], val)) return false;
    }
    return true;
  }

  function applyOrderBy(rows, orderBy) {
    if (!orderBy) return rows;
    const specs = Array.isArray(orderBy) ? orderBy : [orderBy];
    return [...rows].sort((a, b) => {
      for (const spec of specs) {
        for (const [field, dir] of Object.entries(spec)) {
          const cmp = compareValues(a[field], b[field]);
          if (cmp !== 0) return dir === 'desc' ? -cmp : cmp;
        }
      }
      return 0;
    });
  }

  function hydrateRow(modelName, row, args = {}) {
    if (!row) return null;
    const copy = structuredClone(row);
    const modelRels = RELATIONS[modelName] || {};

    if (args.include) {
      for (const [relName, relOpt] of Object.entries(args.include)) {
        if (!relOpt) continue;
        const rel = modelRels[relName];
        if (!rel) continue;
        const targetRows = state.tables[rel.model];
        const subArgs = typeof relOpt === 'object' ? relOpt : {};
        if (rel.type === 'belongsTo') {
          const found = targetRows.find((r) => r[rel.pk] === row[rel.fk]) || null;
          copy[relName] = found ? hydrateRow(rel.model, found, subArgs) : null;
        } else if (rel.type === 'one') {
          const found = targetRows.find((r) => r[rel.fk] === row[rel.pk]) || null;
          copy[relName] = found ? hydrateRow(rel.model, found, subArgs) : null;
        } else {
          let list = targetRows.filter(
            (r) => r[rel.fk] === row[rel.pk] && (!subArgs.where || matchWhere(rel.model, r, subArgs.where))
          );
          if (subArgs.orderBy) list = applyOrderBy(list, subArgs.orderBy);
          copy[relName] = list.map((item) => hydrateRow(rel.model, item, subArgs));
        }
      }
    }

    if (args.select) {
      const selected = {};
      for (const [k, v] of Object.entries(args.select)) {
        if (!v) continue;
        if (modelRels[k]) {
          const hydrated = hydrateRow(modelName, row, { include: { [k]: v } });
          selected[k] = hydrated[k];
        } else {
          selected[k] = copy[k];
        }
      }
      return selected;
    }

    return copy;
  }

  function assertUniques(modelName, candidate, ignorePk = null) {
    const meta = MODEL_META[modelName];
    for (const fields of meta.uniques) {
      if (fields.some((f) => candidate[f] === null || candidate[f] === undefined)) continue;
      const conflict = state.tables[modelName].find(
        (r) => r[meta.pk] !== ignorePk && fields.every((f) => r[f] === candidate[f])
      );
      if (conflict) {
        const err = new Error(`Unique constraint failed on ${modelName}(${fields.join(',')})`);
        err.code = 'P2002';
        throw err;
      }
    }
  }

  function buildDefaults(modelName, data) {
    const now = new Date();
    const row = { ...data };
    const meta = MODEL_META[modelName];

    if (meta.autoIncrement) {
      if (row[meta.pk] === undefined) {
        state.seqs[modelName] = (state.seqs[modelName] || 0) + 1;
        row[meta.pk] = state.seqs[modelName];
      }
    } else if (meta.pk === 'id' && !row.id) {
      row.id = crypto.randomUUID();
    }

    if (row.createdAt === undefined && !['productVariantGroup', 'storeSettings', 'receiptSettings', 'orderItem', 'orderItemOption', 'orderPayment'].includes(modelName)) {
      row.createdAt = now;
    }
    if (
      row.updatedAt === undefined &&
      [
        'store',
        'user',
        'device',
        'subscription',
        'category',
        'variantGroup',
        'variantOption',
        'product',
        'reservation',
        'order',
        'orderItem',
        'storeSettings',
        'receiptSettings'
      ].includes(modelName)
    ) {
      row.updatedAt = now;
    }

    // Apply Prisma schema defaults per model
    if (modelName === 'store') row.status ??= 'active';
    if (modelName === 'user') row.status ??= 'active';
    if (modelName === 'device') row.lastSeenAt ??= now;
    if (modelName === 'otpCode') row.attempts ??= 0;
    if (modelName === 'trialClaim') row.claimedAt ??= now;
    if (modelName === 'subscription') {
      row.graceDays ??= 2;
      row.lastReminderStage ??= 'none';
    }
    if (modelName === 'subscriptionPayment') row.status ??= 'pending';
    if (modelName === 'category') row.sortOrder ??= 0;
    if (modelName === 'variantGroup') {
      row.isRequired ??= false;
      row.selectionType ??= 'single';
      row.sortOrder ??= 0;
    }
    if (modelName === 'variantOption') {
      row.extraPrice ??= 0;
      row.extraCostPrice ??= 0;
      row.isAvailable ??= true;
      row.sortOrder ??= 0;
    }
    if (modelName === 'product') {
      row.isOpenPrice ??= false;
      row.unit ??= 'pcs';
      row.allowDecimalQty ??= false;
      row.trackStock ??= false;
      row.stockQty = Number(row.stockQty ?? 0);
      row.status ??= 'available';
    }
    if (modelName === 'productVariantGroup') row.sortOrder ??= 0;
    if (modelName === 'shift') {
      row.openedAt ??= now;
      row.status ??= 'open';
    }
    if (modelName === 'reservation') {
      row.dpAmount ??= 0;
      row.status ??= 'pending';
    }
    if (modelName === 'order') {
      row.status ??= 'open';
      row.isSavedOpenBill ??= false;
      row.subtotal ??= 0;
      row.discountValue ??= 0;
      row.discountAmount ??= 0;
      row.dpDeduction ??= 0;
      row.serviceAmount ??= 0;
      row.taxAmount ??= 0;
      row.taxInclusive ??= false;
      row.roundingAmount ??= 0;
      row.totalAmount ??= 0;
      row.paidAmount ??= 0;
      row.totalCostAmount ??= 0;
    }
    if (modelName === 'orderItem') {
      row.unit ??= 'pcs';
      row.qty = Number(row.qty ?? 1);
      row.unitCostPrice ??= 0;
      row.discountValue ??= 0;
      row.discountAmount ??= 0;
      row.lineCostTotal ??= 0;
      row.isVoided ??= false;
    }
    if (modelName === 'orderItemOption') {
      row.extraPrice ??= 0;
      row.extraCostPrice ??= 0;
    }
    if (modelName === 'orderPayment') {
      row.partIndex ??= 1;
      row.changeAmount ??= 0;
      row.paidAt ??= now;
    }
    if (modelName === 'cancelRequest') row.status ??= 'pending';
    if (modelName === 'storeSettings') {
      row.enableTablesOrderType ??= true;
      row.enableKitchenReceipt ??= true;
      row.enableReservations ??= false;
      row.timezone ??= 'Asia/Jakarta';
      row.taxEnabled ??= false;
      row.taxRate = Number(row.taxRate ?? 11);
      row.taxInclusive ??= false;
      row.serviceEnabled ??= false;
      row.serviceRate = Number(row.serviceRate ?? 5);
      row.roundingUnit ??= 0;
      row.cashierMaxDiscountPct = Number(row.cashierMaxDiscountPct ?? 10);
      row.cashDiffAlertThreshold ??= 10000;
      row.lowStockThreshold = Number(row.lowStockThreshold ?? 5);
      row.txNotifMode ??= 'every';
      row.txNotifMinAmount ??= 0;
    }
    if (modelName === 'receiptSettings') {
      row.showCashierName ??= true;
      row.showTableNumber ??= true;
      row.showOrderType ??= true;
      row.showCustomerName ??= true;
      row.showTaxDetail ??= true;
    }

    return row;
  }

  function applyPatch(modelName, row, data) {
    const updated = { ...row };
    for (const [k, v] of Object.entries(data)) {
      if (v === undefined) continue;
      if (v && typeof v === 'object' && !(v instanceof Date) && !Array.isArray(v)) {
        if ('increment' in v) {
          updated[k] = Number(updated[k] || 0) + Number(v.increment);
          continue;
        }
        if ('decrement' in v) {
          updated[k] = Number(updated[k] || 0) - Number(v.decrement);
          continue;
        }
      }
      updated[k] = v;
    }
    if ('updatedAt' in updated) {
      updated.updatedAt = data.updatedAt ?? new Date();
    }
    return updated;
  }

  function makeDelegate(modelName) {
    const meta = MODEL_META[modelName];
    return {
      async findUnique(args = {}) {
        const found = state.tables[modelName].find((r) => matchWhere(modelName, r, args.where)) || null;
        return hydrateRow(modelName, found, args);
      },
      async findFirst(args = {}) {
        let rows = state.tables[modelName].filter((r) => matchWhere(modelName, r, args.where));
        if (args.orderBy) rows = applyOrderBy(rows, args.orderBy);
        return hydrateRow(modelName, rows[0] || null, args);
      },
      async findMany(args = {}) {
        let rows = state.tables[modelName].filter((r) => matchWhere(modelName, r, args.where));
        if (args.orderBy) rows = applyOrderBy(rows, args.orderBy);
        if (args.skip) rows = rows.slice(args.skip);
        if (args.take !== undefined) rows = rows.slice(0, args.take);
        return rows.map((r) => hydrateRow(modelName, r, args));
      },
      async count(args = {}) {
        return state.tables[modelName].filter((r) => matchWhere(modelName, r, args.where)).length;
      },
      async create(args) {
        const row = buildDefaults(modelName, args.data);
        assertUniques(modelName, row);
        state.tables[modelName].push(row);
        return hydrateRow(modelName, row, args);
      },
      async createMany(args) {
        let count = 0;
        for (const item of args.data) {
          const row = buildDefaults(modelName, item);
          try {
            assertUniques(modelName, row);
            state.tables[modelName].push(row);
            count += 1;
          } catch (err) {
            if (args.skipDuplicates && err.code === 'P2002') continue;
            throw err;
          }
        }
        return { count };
      },
      async update(args) {
        const idx = state.tables[modelName].findIndex((r) => matchWhere(modelName, r, args.where));
        if (idx === -1) {
          const err = new Error(`Record to update not found on ${modelName}`);
          err.code = 'P2025';
          throw err;
        }
        const nextRow = applyPatch(modelName, state.tables[modelName][idx], args.data);
        assertUniques(modelName, nextRow, nextRow[meta.pk]);
        state.tables[modelName][idx] = nextRow;
        return hydrateRow(modelName, nextRow, args);
      },
      async updateMany(args) {
        let count = 0;
        for (let i = 0; i < state.tables[modelName].length; i += 1) {
          if (matchWhere(modelName, state.tables[modelName][i], args.where)) {
            const nextRow = applyPatch(modelName, state.tables[modelName][i], args.data);
            assertUniques(modelName, nextRow, nextRow[meta.pk]);
            state.tables[modelName][i] = nextRow;
            count += 1;
          }
        }
        return { count };
      },
      async upsert(args) {
        const idx = state.tables[modelName].findIndex((r) => matchWhere(modelName, r, args.where));
        if (idx >= 0) {
          const nextRow = applyPatch(modelName, state.tables[modelName][idx], args.update);
          assertUniques(modelName, nextRow, nextRow[meta.pk]);
          state.tables[modelName][idx] = nextRow;
          return hydrateRow(modelName, nextRow, args);
        }
        const created = buildDefaults(modelName, args.create);
        assertUniques(modelName, created);
        state.tables[modelName].push(created);
        return hydrateRow(modelName, created, args);
      },
      async delete(args) {
        const idx = state.tables[modelName].findIndex((r) => matchWhere(modelName, r, args.where));
        if (idx === -1) {
          const err = new Error(`Record to delete not found on ${modelName}`);
          err.code = 'P2025';
          throw err;
        }
        const [removed] = state.tables[modelName].splice(idx, 1);
        cascadeDelete(modelName, removed);
        return hydrateRow(modelName, removed, args);
      },
      async deleteMany(args = {}) {
        const kept = [];
        const removed = [];
        for (const r of state.tables[modelName]) {
          if (!args.where || matchWhere(modelName, r, args.where)) {
            removed.push(r);
          } else {
            kept.push(r);
          }
        }
        state.tables[modelName] = kept;
        for (const r of removed) cascadeDelete(modelName, r);
        return { count: removed.length };
      }
    };
  }

  function cascadeDelete(modelName, row) {
    if (modelName === 'store') {
      for (const sp of state.tables.subscriptionPayment) {
        if (sp.storeId === row.id) sp.storeId = null;
      }
      for (const tbl of Object.keys(MODEL_META)) {
        if (['store', 'trialClaim', 'subscriptionPayment'].includes(tbl)) continue;
        state.tables[tbl] = state.tables[tbl].filter((r) => r.storeId !== row.id);
      }
    }
    if (modelName === 'order') {
      const itemIds = new Set(state.tables.orderItem.filter((i) => i.orderId === row.id).map((i) => i.id));
      state.tables.orderItemOption = state.tables.orderItemOption.filter((o) => !itemIds.has(o.orderItemId));
      state.tables.orderItem = state.tables.orderItem.filter((i) => i.orderId !== row.id);
      state.tables.orderPayment = state.tables.orderPayment.filter((p) => p.orderId !== row.id);
      state.tables.cancelRequest = state.tables.cancelRequest.filter((c) => c.orderId !== row.id);
    }
    if (modelName === 'variantGroup') {
      state.tables.variantOption = state.tables.variantOption.filter((o) => o.groupId !== row.id);
      state.tables.productVariantGroup = state.tables.productVariantGroup.filter((p) => p.variantGroupId !== row.id);
    }
  }

  const client = {
    async $transaction(fn) {
      const snapshot = structuredClone(state);
      try {
        return await fn(client);
      } catch (err) {
        state = snapshot;
        throw err;
      }
    },
    async $disconnect() {}
  };

  for (const modelName of Object.keys(MODEL_META)) {
    client[modelName] = makeDelegate(modelName);
  }

  return client;
}

module.exports = { createInMemoryPrisma };
