const express = require('express');
const { z } = require('zod');
const { AppError, asyncHandler } = require('../../lib/errors');
const { roundDecimalQty } = require('../../lib/money');
const { appendSyncChange } = require('../../lib/syncAppend');
const { validate } = require('../../middleware/validate');
const { requireRole } = require('../../middleware/rbac');
const { recordAuditLog } = require('../auth/auth.service');

const PRODUCT_INCLUDE = {
  category: true,
  variantGroups: {
    orderBy: { sortOrder: 'asc' },
    include: {
      variantGroup: {
        include: {
          options: { orderBy: { sortOrder: 'asc' } }
        }
      }
    }
  }
};

function formatVariantOption(opt, role) {
  if (!opt) return null;
  const o = { ...opt };
  if (role !== 'owner') delete o.extraCostPrice;
  return o;
}

function formatVariantGroup(group, role) {
  if (!group) return null;
  const out = { ...group };
  if (Array.isArray(out.options)) {
    out.options = out.options.map((opt) => formatVariantOption(opt, role));
  }
  return out;
}

async function validateProductLinks({ prisma, storeId, categoryId, variantGroupIds }) {
  if (categoryId !== undefined) {
    const cat = await prisma.category.findFirst({ where: { id: categoryId, storeId } });
    if (!cat) throw new AppError(404, 'CATEGORY_NOT_FOUND', 'Kategori tidak ditemukan.');
  }
  if (variantGroupIds === undefined) return undefined;
  const uniqueIds = Array.from(new Set(variantGroupIds));
  if (uniqueIds.length > 0) {
    const groups = await prisma.variantGroup.findMany({
      where: { id: { in: uniqueIds }, storeId }
    });
    if (groups.length !== uniqueIds.length) {
      throw new AppError(400, 'INVALID_VARIANT_GROUP', 'Grup varian tidak valid untuk toko ini.');
    }
  }
  return uniqueIds;
}

function formatProduct(product, role) {
  if (!product) return null;
  const out = {
    ...product,
    stockQty: Number(product.stockQty ?? 0)
  };
  if (role !== 'owner') {
    delete out.costPrice;
  }
  if (Array.isArray(out.variantGroups)) {
    out.variantGroups = out.variantGroups.map((pvg) => ({
      ...pvg,
      variantGroup: pvg.variantGroup ? formatVariantGroup(pvg.variantGroup, role) : null
    }));
  }
  return out;
}

function createCategoriesRouter({ prisma, io, clock = () => new Date(), authMiddleware, writableMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const categories = await prisma.category.findMany({
        where: { storeId: req.auth.storeId },
        orderBy: { sortOrder: 'asc' }
      });
      res.status(200).json({ categories });
    })
  );

  router.post(
    '/',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(
      z.object({
        name: z.string().trim().min(1).max(80),
        sortOrder: z.number().int().min(0).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const category = await prisma.category.create({
        data: {
          storeId: req.auth.storeId,
          name: req.body.name,
          sortOrder: req.body.sortOrder ?? 0
        }
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'category',
        entityId: category.id,
        action: 'upsert',
        payload: category,
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('catalog:updated', { type: 'category', id: category.id });
      res.status(201).json({ category });
    })
  );

  router.patch(
    '/:id',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(
      z.object({
        name: z.string().trim().min(1).max(80).optional(),
        sortOrder: z.number().int().min(0).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const existing = await prisma.category.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!existing) throw new AppError(404, 'CATEGORY_NOT_FOUND', 'Kategori tidak ditemukan.');

      const category = await prisma.category.update({
        where: { id: existing.id },
        data: { ...req.body, updatedAt: now }
      });
      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'category',
        entityId: category.id,
        action: 'upsert',
        payload: category,
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('catalog:updated', { type: 'category', id: category.id });
      res.status(200).json({ category });
    })
  );

  router.delete(
    '/:id',
    writableMiddleware,
    requireRole('owner', 'manager'),
    asyncHandler(async (req, res) => {
      const now = clock();
      const existing = await prisma.category.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!existing) throw new AppError(404, 'CATEGORY_NOT_FOUND', 'Kategori tidak ditemukan.');

      const activeProducts = await prisma.product.count({
        where: { storeId: req.auth.storeId, categoryId: existing.id, deletedAt: null }
      });
      if (activeProducts > 0) {
        throw new AppError(400, 'CATEGORY_IN_USE', 'Kategori masih memiliki produk aktif.');
      }

      await prisma.category.delete({ where: { id: existing.id } });
      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'category',
        entityId: existing.id,
        action: 'delete',
        payload: { id: existing.id },
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('catalog:updated', { type: 'category', id: existing.id });
      res.status(200).json({ ok: true });
    })
  );

  return router;
}

const optionSchema = z.object({
  id: z.string().min(1).optional(),
  name: z.string().trim().min(1).max(80),
  extraPrice: z.number().int().min(0).default(0),
  extraCostPrice: z.number().int().min(0).default(0),
  isAvailable: z.boolean().default(true),
  sortOrder: z.number().int().min(0).default(0)
});

function createVariantGroupsRouter({ prisma, io, clock = () => new Date(), authMiddleware, writableMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const groups = await prisma.variantGroup.findMany({
        where: { storeId: req.auth.storeId },
        include: { options: { orderBy: { sortOrder: 'asc' } } },
        orderBy: { sortOrder: 'asc' }
      });
      res.status(200).json({ variantGroups: groups.map((g) => formatVariantGroup(g, req.auth.role)) });
    })
  );

  router.post(
    '/',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(
      z.object({
        id: z.string().min(1).optional(),
        name: z.string().trim().min(1).max(80),
        isRequired: z.boolean().default(false),
        selectionType: z.enum(['single', 'multi']).default('single'),
        sortOrder: z.number().int().min(0).default(0),
        options: z.array(optionSchema).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const group = await prisma.$transaction(async (tx) => {
        const created = await tx.variantGroup.create({
          data: {
            ...(req.body.id ? { id: req.body.id } : {}),
            storeId: req.auth.storeId,
            name: req.body.name,
            isRequired: req.body.isRequired,
            selectionType: req.body.selectionType,
            sortOrder: req.body.sortOrder
          }
        });
        if (req.body.options && req.body.options.length > 0) {
          for (const opt of req.body.options) {
            await tx.variantOption.create({
              data: {
                ...(opt.id ? { id: opt.id } : {}),
                storeId: req.auth.storeId,
                groupId: created.id,
                name: opt.name,
                extraPrice: opt.extraPrice,
                extraCostPrice: req.auth.role === 'owner' ? opt.extraCostPrice : 0,
                isAvailable: opt.isAvailable,
                sortOrder: opt.sortOrder
              }
            });
          }
        }
        return tx.variantGroup.findUnique({
          where: { id: created.id },
          include: { options: { orderBy: { sortOrder: 'asc' } } }
        });
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'variant_group',
        entityId: group.id,
        action: 'upsert',
        payload: group,
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('catalog:updated', { type: 'variant_group', id: group.id });
      res.status(201).json({ variantGroup: formatVariantGroup(group, req.auth.role) });
    })
  );

  router.post(
    '/:id/options',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(optionSchema),
    asyncHandler(async (req, res) => {
      const now = clock();
      const group = await prisma.variantGroup.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!group) throw new AppError(404, 'VARIANT_GROUP_NOT_FOUND', 'Grup varian tidak ditemukan.');

      const option = await prisma.variantOption.create({
        data: {
          ...(req.body.id ? { id: req.body.id } : {}),
          storeId: req.auth.storeId,
          groupId: group.id,
          ...req.body,
          extraCostPrice: req.auth.role === 'owner' ? req.body.extraCostPrice : 0
        }
      });

      const fullGroup = await prisma.variantGroup.findUnique({
        where: { id: group.id },
        include: { options: { orderBy: { sortOrder: 'asc' } } }
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'variant_group',
        entityId: fullGroup.id,
        action: 'upsert',
        payload: fullGroup,
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('catalog:updated', { type: 'variant_group', id: group.id });

      res.status(201).json({ option: formatVariantOption(option, req.auth.role) });
    })
  );

  router.patch(
    '/:groupId/options/:optionId',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(optionSchema.partial()),
    asyncHandler(async (req, res) => {
      const now = clock();
      const option = await prisma.variantOption.findFirst({
        where: { id: req.params.optionId, groupId: req.params.groupId, storeId: req.auth.storeId }
      });
      if (!option) throw new AppError(404, 'VARIANT_OPTION_NOT_FOUND', 'Opsi varian tidak ditemukan.');

      const data = { ...req.body };
      delete data.id;
      if (req.auth.role !== 'owner') delete data.extraCostPrice;
      const updated = await prisma.variantOption.update({ where: { id: option.id }, data });

      const fullGroup = await prisma.variantGroup.findUnique({
        where: { id: req.params.groupId },
        include: { options: { orderBy: { sortOrder: 'asc' } } }
      });

      if (fullGroup) {
        await appendSyncChange(prisma, {
          storeId: req.auth.storeId,
          entityType: 'variant_group',
          entityId: fullGroup.id,
          action: 'upsert',
          payload: fullGroup,
          deviceId: req.auth.deviceId,
          now
        });
        if (io) io.to(`store:${req.auth.storeId}`).emit('catalog:updated', { type: 'variant_group', id: fullGroup.id });
      }

      res.status(200).json({ option: formatVariantOption(updated, req.auth.role) });
    })
  );

  router.delete(
    '/:id',
    writableMiddleware,
    requireRole('owner', 'manager'),
    asyncHandler(async (req, res) => {
      const group = await prisma.variantGroup.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId }
      });
      if (!group) throw new AppError(404, 'VARIANT_GROUP_NOT_FOUND', 'Grup varian tidak ditemukan.');

      await prisma.variantGroup.delete({ where: { id: group.id } });
      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'variant_group',
        entityId: group.id,
        action: 'delete',
        payload: { id: group.id },
        deviceId: req.auth.deviceId,
        now: clock()
      });
      res.status(200).json({ ok: true });
    })
  );

  return router;
}

function createProductsRouter({ prisma, io, clock = () => new Date(), authMiddleware, writableMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware);

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const where = {
        storeId: req.auth.storeId,
        deletedAt: null,
        ...(req.query.categoryId ? { categoryId: String(req.query.categoryId) } : {}),
        ...(req.query.status ? { status: String(req.query.status) } : {}),
        ...(req.query.sku ? { sku: String(req.query.sku) } : {}),
        ...(req.query.q ? { name: { contains: String(req.query.q), mode: 'insensitive' } } : {})
      };

      let products = await prisma.product.findMany({
        where,
        include: PRODUCT_INCLUDE,
        orderBy: { name: 'asc' }
      });

      if (req.query.lowStock === 'true') {
        const settings = await prisma.storeSettings.findUnique({ where: { storeId: req.auth.storeId } });
        const threshold = Number(settings ? settings.lowStockThreshold : 5);
        products = products.filter((p) => p.trackStock && Number(p.stockQty) <= threshold);
      }

      res.status(200).json({
        products: products.map((p) => formatProduct(p, req.auth.role))
      });
    })
  );

  router.get(
    '/barcode/:sku',
    asyncHandler(async (req, res) => {
      const product = await prisma.product.findFirst({
        where: {
          storeId: req.auth.storeId,
          sku: req.params.sku,
          deletedAt: null
        },
        include: PRODUCT_INCLUDE
      });
      if (!product) {
        throw new AppError(404, 'PRODUCT_NOT_FOUND', 'Produk dengan barcode tersebut tidak ditemukan.');
      }
      res.status(200).json({ product: formatProduct(product, req.auth.role) });
    })
  );

  router.get(
    '/:id/stock-movements',
    requireRole('owner', 'manager'),
    asyncHandler(async (req, res) => {
      const movements = await prisma.stockMovement.findMany({
        where: { storeId: req.auth.storeId, productId: req.params.id },
        orderBy: { createdAt: 'desc' },
        take: 100
      });
      res.status(200).json({
        movements: movements.map((m) => ({
          ...m,
          deltaQty: Number(m.deltaQty),
          balanceAfter: Number(m.balanceAfter)
        }))
      });
    })
  );

  router.post(
    '/',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(
      z.object({
        id: z.string().min(1).optional(),
        categoryId: z.string().min(1),
        name: z.string().trim().min(1).max(160),
        sellPrice: z.number().int().min(0),
        costPrice: z.number().int().min(0).nullable().optional(),
        isOpenPrice: z.boolean().default(false),
        sku: z.string().trim().max(80).nullable().optional(),
        unit: z.string().trim().min(1).max(20).default('pcs'),
        allowDecimalQty: z.boolean().default(false),
        trackStock: z.boolean().default(false),
        stockQty: z.number().min(0).default(0),
        status: z.enum(['available', 'out_of_stock', 'archived']).default('available'),
        imageUrl: z.string().trim().max(500).nullable().optional(),
        description: z.string().trim().max(500).nullable().optional(),
        variantGroupIds: z.array(z.string().min(1)).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const variantGroupIds = await validateProductLinks({
        prisma,
        storeId: req.auth.storeId,
        categoryId: req.body.categoryId,
        variantGroupIds: req.body.variantGroupIds
      });

      if (req.body.sku) {
        const dupSku = await prisma.product.findFirst({
          where: { storeId: req.auth.storeId, sku: req.body.sku, deletedAt: null }
        });
        if (dupSku) throw new AppError(409, 'DUPLICATE_SKU', 'Barcode/SKU sudah dipakai produk lain.');
      }

      const initialQty = req.body.trackStock ? roundDecimalQty(req.body.stockQty) : 0;
      const product = await prisma.$transaction(async (tx) => {
        const created = await tx.product.create({
          data: {
            ...(req.body.id ? { id: req.body.id } : {}),
            storeId: req.auth.storeId,
            categoryId: req.body.categoryId,
            name: req.body.name,
            sellPrice: req.body.sellPrice,
            costPrice: req.auth.role === 'owner' ? req.body.costPrice ?? null : null,
            isOpenPrice: req.body.isOpenPrice,
            sku: req.body.sku || null,
            unit: req.body.unit,
            allowDecimalQty: req.body.allowDecimalQty,
            trackStock: req.body.trackStock,
            stockQty: initialQty,
            status: req.body.status,
            imageUrl: req.body.imageUrl || null,
            description: req.body.description || null
          }
        });

        if (variantGroupIds && variantGroupIds.length > 0) {
          for (let i = 0; i < variantGroupIds.length; i += 1) {
            await tx.productVariantGroup.create({
              data: {
                storeId: req.auth.storeId,
                productId: created.id,
                variantGroupId: variantGroupIds[i],
                sortOrder: i
              }
            });
          }
        }

        if (req.body.trackStock && initialQty > 0) {
          await tx.stockMovement.create({
            data: {
              storeId: req.auth.storeId,
              productId: created.id,
              userId: req.auth.userId,
              type: 'in',
              deltaQty: initialQty,
              balanceAfter: initialQty,
              reason: 'Stok awal produk',
              createdAt: now
            }
          });
        }

        return tx.product.findUnique({ where: { id: created.id }, include: PRODUCT_INCLUDE });
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'product',
        entityId: product.id,
        action: 'upsert',
        payload: formatProduct(product, 'owner'),
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('catalog:updated', { type: 'product', id: product.id });
      res.status(201).json({ product: formatProduct(product, req.auth.role) });
    })
  );

  router.patch(
    '/:id',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(
      z.object({
        categoryId: z.string().min(1).optional(),
        name: z.string().trim().min(1).max(160).optional(),
        sellPrice: z.number().int().min(0).optional(),
        costPrice: z.number().int().min(0).nullable().optional(),
        isOpenPrice: z.boolean().optional(),
        sku: z.string().trim().max(80).nullable().optional(),
        unit: z.string().trim().min(1).max(20).optional(),
        allowDecimalQty: z.boolean().optional(),
        trackStock: z.boolean().optional(),
        status: z.enum(['available', 'out_of_stock', 'archived']).optional(),
        imageUrl: z.string().trim().max(500).nullable().optional(),
        description: z.string().trim().max(500).nullable().optional(),
        variantGroupIds: z.array(z.string().min(1)).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const existing = await prisma.product.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId, deletedAt: null }
      });
      if (!existing) throw new AppError(404, 'PRODUCT_NOT_FOUND', 'Produk tidak ditemukan.');

      const variantGroupIds = await validateProductLinks({
        prisma,
        storeId: req.auth.storeId,
        categoryId: req.body.categoryId,
        variantGroupIds: req.body.variantGroupIds
      });

      if (req.body.sku && req.body.sku !== existing.sku) {
        const dupSku = await prisma.product.findFirst({
          where: {
            storeId: req.auth.storeId,
            sku: req.body.sku,
            deletedAt: null,
            NOT: { id: existing.id }
          }
        });
        if (dupSku) throw new AppError(409, 'DUPLICATE_SKU', 'Barcode/SKU sudah dipakai produk lain.');
      }

      const patchData = { ...req.body, updatedAt: now };
      delete patchData.variantGroupIds;
      if (req.auth.role !== 'owner') delete patchData.costPrice;

      const updated = await prisma.$transaction(async (tx) => {
        await tx.product.update({ where: { id: existing.id }, data: patchData });
        if (variantGroupIds !== undefined) {
          await tx.productVariantGroup.deleteMany({ where: { productId: existing.id } });
          for (let i = 0; i < variantGroupIds.length; i += 1) {
            await tx.productVariantGroup.create({
              data: {
                storeId: req.auth.storeId,
                productId: existing.id,
                variantGroupId: variantGroupIds[i],
                sortOrder: i
              }
            });
          }
        }
        return tx.product.findUnique({ where: { id: existing.id }, include: PRODUCT_INCLUDE });
      });

      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'product',
        entityId: updated.id,
        action: 'upsert',
        payload: formatProduct(updated, 'owner'),
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('catalog:updated', { type: 'product', id: updated.id });
      res.status(200).json({ product: formatProduct(updated, req.auth.role) });
    })
  );

  router.post(
    '/:id/stock-adjust',
    writableMiddleware,
    requireRole('owner', 'manager'),
    validate(
      z.object({
        type: z.enum(['in', 'out', 'opname']),
        deltaQty: z.number().min(0).optional(),
        targetQty: z.number().min(0).optional(),
        reason: z.string().trim().max(200).optional()
      })
    ),
    asyncHandler(async (req, res) => {
      const now = clock();
      const product = await prisma.$transaction(async (tx) => {
        const current = await tx.product.findFirst({
          where: { id: req.params.id, storeId: req.auth.storeId, deletedAt: null }
        });
        if (!current) throw new AppError(404, 'PRODUCT_NOT_FOUND', 'Produk tidak ditemukan.');
        if (!current.trackStock) {
          throw new AppError(400, 'STOCK_NOT_TRACKED', 'Pelacakan stok belum diaktifkan untuk produk ini.');
        }

        const currentQty = Number(current.stockQty);
        let signedDelta;
        let nextQty;

        if (req.body.type === 'in') {
          if (req.body.deltaQty === undefined) throw new AppError(400, 'QTY_REQUIRED', 'deltaQty wajib diisi.');
          signedDelta = roundDecimalQty(req.body.deltaQty);
          nextQty = Math.round((currentQty + signedDelta) * 1000) / 1000;
        } else if (req.body.type === 'out') {
          if (req.body.deltaQty === undefined) throw new AppError(400, 'QTY_REQUIRED', 'deltaQty wajib diisi.');
          const outQty = roundDecimalQty(req.body.deltaQty);
          signedDelta = -outQty;
          nextQty = Math.round((currentQty - outQty) * 1000) / 1000;
        } else {
          if (req.body.targetQty === undefined) throw new AppError(400, 'QTY_REQUIRED', 'targetQty wajib diisi.');
          nextQty = roundDecimalQty(req.body.targetQty);
          signedDelta = Math.round((nextQty - currentQty) * 1000) / 1000;
        }

        await tx.product.update({
          where: { id: current.id },
          data: { stockQty: nextQty, updatedAt: now }
        });
        await tx.stockMovement.create({
          data: {
            storeId: req.auth.storeId,
            productId: current.id,
            userId: req.auth.userId,
            type: req.body.type,
            deltaQty: signedDelta,
            balanceAfter: nextQty,
            reason: req.body.reason || null,
            createdAt: now
          }
        });

        return tx.product.findUnique({ where: { id: current.id }, include: PRODUCT_INCLUDE });
      });

      await recordAuditLog(prisma, {
        storeId: req.auth.storeId,
        userId: req.auth.userId,
        deviceId: req.auth.deviceId,
        action: 'STOCK_ADJUSTED',
        entityType: 'product',
        entityId: product.id,
        details: req.body,
        now
      });
      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'product',
        entityId: product.id,
        action: 'upsert',
        payload: formatProduct(product, 'owner'),
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('catalog:updated', { type: 'product', id: product.id });
      res.status(200).json({ product: formatProduct(product, req.auth.role) });
    })
  );

  router.delete(
    '/:id',
    writableMiddleware,
    requireRole('owner', 'manager'),
    asyncHandler(async (req, res) => {
      const now = clock();
      const existing = await prisma.product.findFirst({
        where: { id: req.params.id, storeId: req.auth.storeId, deletedAt: null }
      });
      if (!existing) throw new AppError(404, 'PRODUCT_NOT_FOUND', 'Produk tidak ditemukan.');

      await prisma.product.update({
        where: { id: existing.id },
        data: { deletedAt: now, updatedAt: now }
      });
      await appendSyncChange(prisma, {
        storeId: req.auth.storeId,
        entityType: 'product',
        entityId: existing.id,
        action: 'delete',
        payload: { id: existing.id },
        deviceId: req.auth.deviceId,
        now
      });
      if (io) io.to(`store:${req.auth.storeId}`).emit('catalog:updated', { type: 'product', id: existing.id });
      res.status(200).json({ ok: true });
    })
  );

  return router;
}

module.exports = {
  createCategoriesRouter,
  createVariantGroupsRouter,
  createProductsRouter,
  formatVariantGroup,
  formatVariantOption,
  formatProduct,
  validateProductLinks,
  PRODUCT_INCLUDE
};
