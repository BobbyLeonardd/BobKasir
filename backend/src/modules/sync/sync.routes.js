const express = require('express');
const { z } = require('zod');
const { AppError, asyncHandler } = require('../../lib/errors');
const { appendSyncChange } = require('../../lib/syncAppend');
const { validate } = require('../../middleware/validate');
const { computeSubscriptionState, issueSubscriptionToken } = require('../../middleware/subscription');
const {
  createOrderWithTx,
  formatOrder,
  notifyStoreSupervisors,
  ORDER_INCLUDE
} = require('../orders/orders.service');
const {
  formatVariantGroup,
  formatProduct,
  validateProductLinks,
  PRODUCT_INCLUDE
} = require('../catalog/catalog.routes');

const HPP_FIELDS = new Set(['costPrice', 'extraCostPrice', 'totalCostAmount', 'unitCostPrice', 'lineCostTotal']);

const syncOrderPayloadSchema = z.object({
  id: z.string().min(1).optional(),
  receiptNumber: z.string().trim().max(60).optional(),
  orderType: z.enum(['dine_in', 'takeaway', 'take_away', 'delivery', 'reguler']).optional().nullable(),
  tableNumber: z.string().trim().max(30).optional().nullable(),
  customerName: z.string().trim().max(120).optional().nullable(),
  notes: z.string().trim().max(300).optional().nullable(),
  discountType: z.enum(['nominal', 'percent']).optional().nullable(),
  discountValue: z.number().min(0).optional(),
  dpDeduction: z.number().int().min(0).optional(),
  reservationId: z.string().min(1).optional().nullable(),
  saveAsOpenBill: z.boolean().optional(),
  approvalToken: z.string().optional(),
  items: z
    .array(
      z.object({
        id: z.string().min(1).optional(),
        productId: z.string().min(1),
        qty: z.number().positive(),
        unitPrice: z.number().int().min(0).optional(),
        selectedOptionIds: z.array(z.string().min(1)).optional(),
        discountType: z.enum(['nominal', 'percent']).optional(),
        discountValue: z.number().min(0).optional(),
        notes: z.string().trim().max(200).optional()
      })
    )
    .min(1),
  payments: z
    .array(
      z.object({
        method: z.enum(['cash', 'qris_static', 'store_qris', 'edc', 'transfer', 'ewallet']),
        amount: z.number().int().positive(),
        receivedAmount: z.number().int().min(0).optional(),
        splitLabel: z.string().trim().max(60).optional(),
        referenceNumber: z.string().trim().max(80).optional()
      })
    )
    .optional()
});

const syncShiftPayloadSchema = z.object({
  userId: z.string().min(1).optional(),
  deviceId: z.string().min(1).optional(),
  openingCash: z.number().int().min(0).optional(),
  openedAt: z.string().datetime().optional(),
  status: z.enum(['open', 'closed']).optional(),
  closedAt: z.string().datetime().nullable().optional(),
  countedCash: z.number().int().min(0).nullable().optional(),
  expectedCash: z.number().int().nullable().optional(),
  cashDifference: z.number().int().nullable().optional(),
  notes: z.string().trim().max(300).nullable().optional()
});

const syncProductPatchSchema = z.object({
  categoryId: z.string().min(1).nullable().optional(),
  name: z.string().trim().min(1).max(160).optional(),
  sellPrice: z.number().int().min(0).optional(),
  costPrice: z.number().int().min(0).nullable().optional(),
  isOpenPrice: z.boolean().optional(),
  sku: z.string().trim().max(80).nullable().optional(),
  unit: z.string().trim().min(1).max(20).optional(),
  allowDecimalQty: z.boolean().optional(),
  trackStock: z.boolean().optional(),
  stockQty: z.number().min(0).optional(),
  status: z.enum(['available', 'out_of_stock', 'archived']).optional(),
  imageUrl: z.string().trim().max(500).nullable().optional(),
  description: z.string().trim().max(500).nullable().optional(),
  variantGroupIds: z.array(z.string().min(1)).optional()
});

const syncProductCreateSchema = syncProductPatchSchema.extend({
  name: z.string().trim().min(1).max(160),
  sellPrice: z.number().int().min(0)
});

const syncVariantOptionSchema = z.object({
  id: z.string().min(1).optional(),
  name: z.string().trim().min(1).max(80),
  extraPrice: z.number().int().min(0).default(0),
  extraCostPrice: z.number().int().min(0).default(0),
  isAvailable: z.boolean().default(true),
  sortOrder: z.number().int().min(0).default(0)
});

const syncVariantGroupPatchSchema = z.object({
  id: z.string().min(1).optional(),
  name: z.string().trim().min(1).max(80).optional(),
  isRequired: z.boolean().optional(),
  selectionType: z.enum(['single', 'multi']).optional(),
  sortOrder: z.number().int().min(0).optional(),
  options: z.array(syncVariantOptionSchema).optional()
});

const syncVariantGroupCreateSchema = syncVariantGroupPatchSchema.extend({
  name: z.string().trim().min(1).max(80)
});

const syncCategoryPatchSchema = z.object({
  name: z.string().trim().min(1).max(80).optional(),
  sortOrder: z.number().int().min(0).optional()
});

const syncCategoryCreateSchema = syncCategoryPatchSchema.extend({
  name: z.string().trim().min(1).max(80)
});

const syncStoreSettingsSchema = z.object({
  enableTablesOrderType: z.boolean().optional(),
  enableKitchenReceipt: z.boolean().optional(),
  enableReservations: z.boolean().optional(),
  storeQrisImageUrl: z.string().trim().max(500).nullable().optional(),
  timezone: z.enum(['Asia/Jakarta', 'Asia/Makassar', 'Asia/Jayapura']).optional(),
  taxEnabled: z.boolean().optional(),
  taxRate: z.number().min(0).max(100).optional(),
  taxInclusive: z.boolean().optional(),
  serviceEnabled: z.boolean().optional(),
  serviceRate: z.number().min(0).max(100).optional(),
  roundingUnit: z.union([z.literal(0), z.literal(100), z.literal(500), z.literal(1000)]).optional(),
  cashierMaxDiscountPct: z.number().min(0).max(100).optional(),
  cashDiffAlertThreshold: z.number().int().min(0).optional(),
  lowStockThreshold: z.number().min(0).optional(),
  txNotifMode: z.enum(['every', 'above_threshold', 'min_amount', 'hourly', 'off']).optional(),
  txNotifMinAmount: z.number().int().min(0).optional()
});

const syncReceiptSettingsSchema = z.object({
  logoUrl: z.string().trim().max(500).nullable().optional(),
  headerStoreName: z.string().trim().max(120).nullable().optional(),
  address: z.string().trim().max(300).nullable().optional(),
  phone: z.string().trim().max(30).nullable().optional(),
  footerText: z.string().trim().max(300).nullable().optional(),
  showCashierName: z.boolean().optional(),
  showTableNumber: z.boolean().optional(),
  showOrderType: z.boolean().optional(),
  showCustomerName: z.boolean().optional(),
  showTaxDetail: z.boolean().optional()
});

function parseSyncPayload(schema, payload) {
  const parsed = schema.safeParse(payload || {});
  if (!parsed.success) {
    throw new AppError(400, 'VALIDATION_ERROR', 'Payload mutasi sinkronisasi tidak valid.', parsed.error.flatten());
  }
  return parsed.data;
}

function rejectUnsupportedMutation(mut) {
  throw new AppError(
    400,
    'UNSUPPORTED_MUTATION',
    `Kombinasi entitas '${mut.entityType}' dan aksi '${mut.action}' tidak didukung.`
  );
}

function stripHppDeep(value) {
  if (Array.isArray(value)) return value.map(stripHppDeep);
  if (value && typeof value === 'object' && !(value instanceof Date)) {
    const out = {};
    for (const [k, v] of Object.entries(value)) {
      if (HPP_FIELDS.has(k)) continue;
      out[k] = stripHppDeep(v);
    }
    return out;
  }
  return value;
}

function createSyncRouter({ prisma, cfg, fcm, io, clock = () => new Date(), authMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.post(
    '/push',
    validate(
      z.object({
        mutations: z
          .array(
            z.object({
              mutationId: z.string().min(1).max(120),
              entityType: z.enum([
                'order',
                'shift',
                'product',
                'category',
                'store_settings',
                'receipt_settings',
                'variant_group'
              ]),
              entityId: z.string().min(1),
              action: z.enum(['create', 'upsert', 'delete']),
              clientUpdatedAt: z.string().datetime().optional(),
              payload: z.record(z.unknown()).default({})
            })
          )
          .max(100)
      })
    ),
    asyncHandler(async (req, res) => {
      if (req.currentStore.status === 'pending_deletion') {
        throw new AppError(403, 'STORE_PENDING_DELETION', 'Toko sedang dalam masa tunggu penghapusan 14 hari.');
      }

      const now = clock();
      const storeId = req.auth.storeId;
      const settings = await prisma.storeSettings.findUnique({ where: { storeId } });
      const sub = await prisma.subscription.findUnique({ where: { storeId } });
      const subState = computeSubscriptionState(sub, now);
      const graceEndsMs = new Date(subState.graceEndsAt).getTime();

      const results = [];
      const negativeStockAlerts = [];

      for (const mut of req.body.mutations) {
        const existingSync = await prisma.syncChange.findFirst({
          where: { storeId, mutationId: mut.mutationId }
        });
        if (existingSync) {
          results.push({ mutationId: mut.mutationId, status: 'duplicate', seq: existingSync.seq });
          continue;
        }

        const mutDate = mut.clientUpdatedAt ? new Date(mut.clientUpdatedAt) : now;
        if (subState.isLocked && mutDate.getTime() > graceEndsMs) {
          results.push({ mutationId: mut.mutationId, status: 'rejected', code: 'SUBSCRIPTION_LOCKED' });
          continue;
        }

        let outcome;
        try {
          outcome = await prisma.$transaction(async (tx) => {
          if (mut.entityType === 'order') {
            if (mut.action !== 'create') {
              rejectUnsupportedMutation(mut);
            }
            const parsedOrder = parseSyncPayload(syncOrderPayloadSchema, mut.payload);
            const alreadyOrder = await tx.order.findUnique({ where: { id: mut.entityId } });
            if (alreadyOrder) {
              if (alreadyOrder.storeId !== storeId) {
                return { mutationId: mut.mutationId, status: 'rejected', code: 'FORBIDDEN' };
              }
              return { mutationId: mut.mutationId, status: 'duplicate_entity', entityId: mut.entityId };
            }

            const created = await createOrderWithTx({
              tx,
              storeId,
              user: req.currentUser,
              deviceId: req.auth.deviceId,
              deviceCode: req.auth.deviceCode,
              settings,
              cfg,
              now: mutDate,
              payload: { ...parsedOrder, id: mut.entityId, createdAt: mutDate.toISOString() }
            });
            for (const w of created.warnings || []) {
              if (w.code === 'NEGATIVE_STOCK') {
                negativeStockAlerts.push(w);
              }
            }
            const fullOrder = await tx.order.findUnique({
              where: { id: created.order.id },
              include: ORDER_INCLUDE
            });
            const sc = await appendSyncChange(tx, {
              storeId,
              mutationId: mut.mutationId,
              entityType: 'order',
              entityId: fullOrder.id,
              action: 'upsert',
              payload: formatOrder(fullOrder, 'owner'),
              deviceId: req.auth.deviceId,
              now
            });
            return {
              mutationId: mut.mutationId,
              status: 'applied',
              seq: sc.seq,
              warnings: created.warnings
            };
          }

          if (mut.entityType === 'shift') {
            if (mut.action === 'delete') {
              rejectUnsupportedMutation(mut);
            }
            const p = parseSyncPayload(syncShiftPayloadSchema, mut.payload);
            const existingShift = await tx.shift.findUnique({ where: { id: mut.entityId } });
            if (existingShift && existingShift.storeId !== storeId) {
              return { mutationId: mut.mutationId, status: 'rejected', code: 'FORBIDDEN' };
            }

            let savedShift;
            if (existingShift) {
              savedShift = await tx.shift.update({
                where: { id: existingShift.id },
                data: {
                  ...(p.status !== undefined ? { status: p.status } : {}),
                  ...(p.closedAt !== undefined ? { closedAt: p.closedAt ? new Date(p.closedAt) : null } : {}),
                  ...(p.countedCash !== undefined ? { countedCash: p.countedCash } : {}),
                  ...(p.expectedCash !== undefined ? { expectedCash: p.expectedCash } : {}),
                  ...(p.cashDifference !== undefined ? { cashDifference: p.cashDifference } : {}),
                  ...(p.notes !== undefined ? { notes: p.notes } : {})
                }
              });
            } else {
              let targetUserId = req.auth.userId;
              let targetDeviceId = req.auth.deviceId;
              if (req.auth.role === 'owner' || req.auth.role === 'manager') {
                if (p.userId) {
                  const targetUser = await tx.user.findFirst({ where: { id: p.userId, storeId } });
                  if (!targetUser) return { mutationId: mut.mutationId, status: 'rejected', code: 'FORBIDDEN' };
                  targetUserId = targetUser.id;
                }
                if (p.deviceId) {
                  const targetDev = await tx.device.findFirst({ where: { id: p.deviceId, storeId } });
                  if (!targetDev) return { mutationId: mut.mutationId, status: 'rejected', code: 'FORBIDDEN' };
                  targetDeviceId = targetDev.id;
                }
              }
              savedShift = await tx.shift.create({
                data: {
                  id: mut.entityId,
                  storeId,
                  userId: targetUserId,
                  deviceId: targetDeviceId,
                  openingCash: Number(p.openingCash || 0),
                  openedAt: p.openedAt ? new Date(p.openedAt) : mutDate,
                  status: p.status || 'open',
                  closedAt: p.closedAt ? new Date(p.closedAt) : null,
                  countedCash: p.countedCash ?? null,
                  expectedCash: p.expectedCash ?? null,
                  cashDifference: p.cashDifference ?? null,
                  notes: p.notes || null
                }
              });
            }
            const sc = await appendSyncChange(tx, {
              storeId,
              mutationId: mut.mutationId,
              entityType: 'shift',
              entityId: savedShift.id,
              action: 'upsert',
              payload: savedShift,
              deviceId: req.auth.deviceId,
              now
            });
            return { mutationId: mut.mutationId, status: 'applied', seq: sc.seq };
          }

          if (req.auth.role === 'kasir') {
            return { mutationId: mut.mutationId, status: 'rejected', code: 'FORBIDDEN' };
          }

          if (mut.entityType === 'product') {
            const existingProd = await tx.product.findUnique({ where: { id: mut.entityId } });
            if (existingProd && existingProd.storeId !== storeId) {
              return { mutationId: mut.mutationId, status: 'rejected', code: 'FORBIDDEN' };
            }
            if (mut.action === 'delete') {
              if (!existingProd) {
                return { mutationId: mut.mutationId, status: 'not_found' };
              }
              const deletedProd = await tx.product.update({
                where: { id: existingProd.id },
                data: { deletedAt: now, updatedAt: now }
              });
              const sc = await appendSyncChange(tx, {
                storeId,
                mutationId: mut.mutationId,
                entityType: 'product',
                entityId: deletedProd.id,
                action: 'delete',
                payload: { id: deletedProd.id, deletedAt: now.toISOString() },
                deviceId: req.auth.deviceId,
                now
              });
              return { mutationId: mut.mutationId, status: 'applied', seq: sc.seq };
            }

            if (existingProd && mut.clientUpdatedAt && new Date(existingProd.updatedAt) > mutDate) {
              return { mutationId: mut.mutationId, status: 'conflict_ignored', serverUpdatedAt: existingProd.updatedAt };
            }
            const patch = parseSyncPayload(
              existingProd ? syncProductPatchSchema : syncProductCreateSchema,
              mut.payload
            );
            if (patch.categoryId) {
              const cat = await tx.category.findFirst({ where: { id: patch.categoryId, storeId } });
              if (!cat) {
                throw new AppError(404, 'CATEGORY_NOT_FOUND', 'Kategori tidak ditemukan.');
              }
            }
            if (req.auth.role !== 'owner') delete patch.costPrice;
            const variantGroupIds = patch.variantGroupIds;
            delete patch.variantGroupIds;

            const updatedProd = existingProd
              ? await tx.product.update({ where: { id: existingProd.id }, data: { ...patch, updatedAt: now } })
              : await tx.product.create({ data: { id: mut.entityId, storeId, ...patch } });

            const prodId = updatedProd.id;
            if (variantGroupIds !== undefined) {
              const uniqueIds = Array.from(new Set(variantGroupIds));
              if (uniqueIds.length > 0) {
                const groups = await tx.variantGroup.findMany({
                  where: { id: { in: uniqueIds }, storeId }
                });
                if (groups.length !== uniqueIds.length) {
                  throw new AppError(400, 'INVALID_VARIANT_GROUP', 'Grup varian tidak valid untuk toko ini.');
                }
              }
              await tx.productVariantGroup.deleteMany({ where: { productId: prodId } });
              for (let i = 0; i < uniqueIds.length; i += 1) {
                await tx.productVariantGroup.create({
                  data: {
                    storeId,
                    productId: prodId,
                    variantGroupId: uniqueIds[i],
                    sortOrder: i
                  }
                });
              }
            }

            const fullProd = await tx.product.findUnique({
              where: { id: prodId },
              include: PRODUCT_INCLUDE
            });

            const sc = await appendSyncChange(tx, {
              storeId,
              mutationId: mut.mutationId,
              entityType: 'product',
              entityId: fullProd.id,
              action: mut.action,
              payload: formatProduct(fullProd, 'owner'),
              deviceId: req.auth.deviceId,
              now
            });
            return { mutationId: mut.mutationId, status: 'applied', seq: sc.seq };
          }

          if (mut.entityType === 'variant_group') {
            const existingGroup = await tx.variantGroup.findUnique({
              where: { id: mut.entityId },
              include: { options: true }
            });
            if (existingGroup && existingGroup.storeId !== storeId) {
              return { mutationId: mut.mutationId, status: 'rejected', code: 'FORBIDDEN' };
            }
            if (mut.action === 'delete') {
              if (!existingGroup) {
                return { mutationId: mut.mutationId, status: 'not_found' };
              }
              await tx.variantGroup.delete({ where: { id: existingGroup.id } });
              const sc = await appendSyncChange(tx, {
                storeId,
                mutationId: mut.mutationId,
                entityType: 'variant_group',
                entityId: existingGroup.id,
                action: 'delete',
                payload: { id: existingGroup.id },
                deviceId: req.auth.deviceId,
                now
              });
              return { mutationId: mut.mutationId, status: 'applied', seq: sc.seq };
            }

            if (existingGroup && mut.clientUpdatedAt && new Date(existingGroup.updatedAt) > mutDate) {
              return { mutationId: mut.mutationId, status: 'conflict_ignored', serverUpdatedAt: existingGroup.updatedAt };
            }

            const patch = parseSyncPayload(
              existingGroup ? syncVariantGroupPatchSchema : syncVariantGroupCreateSchema,
              mut.payload
            );

            const groupData = {};
            if (patch.name !== undefined) groupData.name = patch.name;
            if (patch.isRequired !== undefined) groupData.isRequired = patch.isRequired;
            if (patch.selectionType !== undefined) groupData.selectionType = patch.selectionType;
            if (patch.sortOrder !== undefined) groupData.sortOrder = patch.sortOrder;

            let savedGroup;
            if (existingGroup) {
              savedGroup = await tx.variantGroup.update({
                where: { id: existingGroup.id },
                data: { ...groupData, updatedAt: now }
              });
            } else {
              savedGroup = await tx.variantGroup.create({
                data: {
                  id: mut.entityId,
                  storeId,
                  ...groupData
                }
              });
            }

            if (patch.options !== undefined) {
              const incomingOptionIds = new Set(patch.options.filter((o) => o.id).map((o) => o.id));
              const currentOptions = await tx.variantOption.findMany({ where: { groupId: savedGroup.id, storeId } });
              for (const curr of currentOptions) {
                if (!incomingOptionIds.has(curr.id)) {
                  await tx.variantOption.delete({ where: { id: curr.id } });
                }
              }
              for (const opt of patch.options) {
                const optExtraCost = req.auth.role === 'owner' ? (opt.extraCostPrice ?? 0) : 0;
                if (opt.id) {
                  const existingOpt = currentOptions.find((o) => o.id === opt.id);
                  if (existingOpt) {
                    await tx.variantOption.update({
                      where: { id: opt.id },
                      data: {
                        name: opt.name,
                        extraPrice: opt.extraPrice ?? existingOpt.extraPrice,
                        ...(req.auth.role === 'owner' && opt.extraCostPrice !== undefined ? { extraCostPrice: optExtraCost } : {}),
                        isAvailable: opt.isAvailable ?? existingOpt.isAvailable,
                        sortOrder: opt.sortOrder ?? existingOpt.sortOrder
                      }
                    });
                  } else {
                    await tx.variantOption.create({
                      data: {
                        id: opt.id,
                        storeId,
                        groupId: savedGroup.id,
                        name: opt.name,
                        extraPrice: opt.extraPrice ?? 0,
                        extraCostPrice: optExtraCost,
                        isAvailable: opt.isAvailable ?? true,
                        sortOrder: opt.sortOrder ?? 0
                      }
                    });
                  }
                } else {
                  await tx.variantOption.create({
                    data: {
                      storeId,
                      groupId: savedGroup.id,
                      name: opt.name,
                      extraPrice: opt.extraPrice ?? 0,
                      extraCostPrice: optExtraCost,
                      isAvailable: opt.isAvailable ?? true,
                      sortOrder: opt.sortOrder ?? 0
                    }
                  });
                }
              }
            }

            const fullGroup = await tx.variantGroup.findUnique({
              where: { id: savedGroup.id },
              include: { options: { orderBy: { sortOrder: 'asc' } } }
            });

            const sc = await appendSyncChange(tx, {
              storeId,
              mutationId: mut.mutationId,
              entityType: 'variant_group',
              entityId: fullGroup.id,
              action: mut.action,
              payload: formatVariantGroup(fullGroup, 'owner'),
              deviceId: req.auth.deviceId,
              now
            });
            return { mutationId: mut.mutationId, status: 'applied', seq: sc.seq };
          }

          if (mut.entityType === 'category') {
            const existingCat = await tx.category.findUnique({ where: { id: mut.entityId } });
            if (existingCat && existingCat.storeId !== storeId) {
              return { mutationId: mut.mutationId, status: 'rejected', code: 'FORBIDDEN' };
            }
            if (mut.action === 'delete') {
              if (!existingCat) {
                return { mutationId: mut.mutationId, status: 'not_found' };
              }
              await tx.category.delete({ where: { id: existingCat.id } });
              const sc = await appendSyncChange(tx, {
                storeId,
                mutationId: mut.mutationId,
                entityType: 'category',
                entityId: existingCat.id,
                action: 'delete',
                payload: { id: existingCat.id },
                deviceId: req.auth.deviceId,
                now
              });
              return { mutationId: mut.mutationId, status: 'applied', seq: sc.seq };
            }

            if (existingCat && mut.clientUpdatedAt && new Date(existingCat.updatedAt) > mutDate) {
              return { mutationId: mut.mutationId, status: 'conflict_ignored', serverUpdatedAt: existingCat.updatedAt };
            }
            const patch = parseSyncPayload(
              existingCat ? syncCategoryPatchSchema : syncCategoryCreateSchema,
              mut.payload
            );
            const savedCat = existingCat
              ? await tx.category.update({ where: { id: existingCat.id }, data: { ...patch, updatedAt: now } })
              : await tx.category.create({ data: { id: mut.entityId, storeId, ...patch } });
            const sc = await appendSyncChange(tx, {
              storeId,
              mutationId: mut.mutationId,
              entityType: 'category',
              entityId: savedCat.id,
              action: mut.action,
              payload: savedCat,
              deviceId: req.auth.deviceId,
              now
            });
            return { mutationId: mut.mutationId, status: 'applied', seq: sc.seq };
          }

          if (mut.entityType === 'store_settings') {
            if (mut.action === 'delete') rejectUnsupportedMutation(mut);
            const patch = parseSyncPayload(syncStoreSettingsSchema, mut.payload);
            const existingSet = await tx.storeSettings.findUnique({ where: { storeId } });
            if (existingSet && mut.clientUpdatedAt && new Date(existingSet.updatedAt) > mutDate) {
              return { mutationId: mut.mutationId, status: 'conflict_ignored', serverUpdatedAt: existingSet.updatedAt };
            }
            const savedSet = await tx.storeSettings.upsert({
              where: { storeId },
              update: { ...patch, updatedAt: now },
              create: { storeId, ...patch }
            });
            const sc = await appendSyncChange(tx, {
              storeId,
              mutationId: mut.mutationId,
              entityType: 'store_settings',
              entityId: storeId,
              action: 'upsert',
              payload: savedSet,
              deviceId: req.auth.deviceId,
              now
            });
            return { mutationId: mut.mutationId, status: 'applied', seq: sc.seq };
          }

          if (mut.entityType === 'receipt_settings') {
            if (mut.action === 'delete') rejectUnsupportedMutation(mut);
            const patch = parseSyncPayload(syncReceiptSettingsSchema, mut.payload);
            const existingRec = await tx.receiptSettings.findUnique({ where: { storeId } });
            if (existingRec && mut.clientUpdatedAt && new Date(existingRec.updatedAt) > mutDate) {
              return { mutationId: mut.mutationId, status: 'conflict_ignored', serverUpdatedAt: existingRec.updatedAt };
            }
            const savedRec = await tx.receiptSettings.upsert({
              where: { storeId },
              update: { ...patch, updatedAt: now },
              create: { storeId, ...patch }
            });
            const sc = await appendSyncChange(tx, {
              storeId,
              mutationId: mut.mutationId,
              entityType: 'receipt_settings',
              entityId: storeId,
              action: 'upsert',
              payload: savedRec,
              deviceId: req.auth.deviceId,
              now
            });
            return { mutationId: mut.mutationId, status: 'applied', seq: sc.seq };
          }

          return rejectUnsupportedMutation(mut);
        });
      } catch (err) {
        if (err instanceof AppError) {
          if (err.code === 'UNSUPPORTED_MUTATION') {
            throw err;
          }
          outcome = {
            mutationId: mut.mutationId,
            status: err.code === 'SUPERVISOR_APPROVAL_REQUIRED' ? 'needs_approval' : 'error',
            entityId: mut.entityId,
            code: err.code,
            message: err.message,
            httpStatus: err.status || err.statusCode
          };
        } else {
          throw err;
        }
      }

      results.push(outcome);
    }

      if (fcm && negativeStockAlerts.length > 0) {
        const names = [...new Set(negativeStockAlerts.map((w) => w.productName))].slice(0, 3).join(', ');
        await notifyStoreSupervisors({
          prisma,
          fcm,
          storeId,
          title: 'Peringatan Stok Negatif (Sync Offline)',
          body: `Stok minus setelah sinkronisasi: ${names}.`,
          data: {
            type: 'negative_stock',
            productIds: negativeStockAlerts.map((w) => w.productId).join(',')
          }
        });
      }

      if (io && results.some((r) => r.status === 'applied')) {
        io.to(`store:${storeId}`).emit('sync:updated', { count: results.length });
      }

      res.status(200).json({ results });
    })
  );

  router.get(
    '/pull',
    asyncHandler(async (req, res) => {
      const now = clock();
      const storeId = req.auth.storeId;
      const sinceSeq = Math.max(0, Number(req.query.sinceSeq || 0));
      const [latestChange, sub, activeStaff] = await Promise.all([
        prisma.syncChange.findFirst({ where: { storeId }, orderBy: { seq: 'desc' } }),
        prisma.subscription.findUnique({ where: { storeId } }),
        prisma.user.findMany({ where: { storeId, status: 'active' }, orderBy: { createdAt: 'asc' } })
      ]);
      const currentSeq = latestChange ? latestChange.seq : 0;
      const subscriptionToken = issueSubscriptionToken(req.currentStore, sub, cfg, now);
      const staffPinDirectory = activeStaff.map((u) => ({
        id: u.id,
        name: u.name,
        role: u.role,
        pinOfflineVerifier: u.pinOfflineVerifier || null
      }));

      if (sinceSeq <= 0) {
        const [store, storeSettings, receiptSettings, categories, variantGroups, products, activeOrders, currentShift, reservations] =
          await Promise.all([
            prisma.store.findUnique({ where: { id: storeId } }),
            prisma.storeSettings.findUnique({ where: { storeId } }),
            prisma.receiptSettings.findUnique({ where: { storeId } }),
            prisma.category.findMany({ where: { storeId }, orderBy: { sortOrder: 'asc' } }),
            prisma.variantGroup.findMany({
              where: { storeId },
              include: { options: { orderBy: { sortOrder: 'asc' } } },
              orderBy: { sortOrder: 'asc' }
            }),
            prisma.product.findMany({
              where: { storeId, deletedAt: null },
              include: { variantGroups: true }
            }),
            prisma.order.findMany({
              where: { storeId, status: { in: ['open', 'pending_cancel'] } },
              include: ORDER_INCLUDE
            }),
            prisma.shift.findFirst({
              where: { storeId, deviceId: req.auth.deviceId, status: 'open' }
            }),
            prisma.reservation.findMany({ where: { storeId } })
          ]);

        const snapshotRaw = {
          store,
          storeSettings,
          receiptSettings,
          categories,
          variantGroups,
          products: products.map((p) => ({ ...p, stockQty: Number(p.stockQty ?? 0) })),
          activeOrders: activeOrders.map((o) => formatOrder(o, req.auth.role)),
          currentShift,
          reservations,
          staffPinDirectory
        };

        return res.status(200).json({
          fullSync: true,
          currentSeq,
          nextSeq: currentSeq,
          hasMore: false,
          subscriptionToken,
          staffPinDirectory,
          snapshot: req.auth.role === 'owner' ? snapshotRaw : stripHppDeep(snapshotRaw),
          changes: []
        });
      }

      const changesRaw = await prisma.syncChange.findMany({
        where: { storeId, seq: { gt: sinceSeq } },
        orderBy: { seq: 'asc' },
        take: 501
      });
      const hasMore = changesRaw.length > 500;
      const changes = hasMore ? changesRaw.slice(0, 500) : changesRaw;
      const nextSeq = changes.length > 0 ? changes[changes.length - 1].seq : sinceSeq;

      const sanitized =
        req.auth.role === 'owner'
          ? changes
          : changes.map((c) => ({ ...c, payload: stripHppDeep(c.payload) }));

      return res.status(200).json({
        fullSync: false,
        currentSeq,
        nextSeq,
        hasMore,
        subscriptionToken,
        staffPinDirectory,
        changes: sanitized
      });
    })
  );

  return router;
}

module.exports = { createSyncRouter };
