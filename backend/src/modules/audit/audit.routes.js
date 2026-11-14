const express = require('express');
const { asyncHandler } = require('../../lib/errors');
const { requireRole } = require('../../middleware/rbac');

function createAuditRouter({ prisma, authMiddleware }) {
  const router = express.Router();
  router.use(authMiddleware, requireRole('owner', 'manager'));

  router.get(
    '/',
    asyncHandler(async (req, res) => {
      const limit = Math.min(200, Math.max(1, Number(req.query.limit || 50)));
      const where = {
        storeId: req.auth.storeId,
        ...(req.query.action ? { action: String(req.query.action) } : {}),
        ...(req.query.entityType ? { entityType: String(req.query.entityType) } : {})
      };

      const logs = await prisma.auditLog.findMany({
        where,
        include: {
          user: { select: { id: true, name: true, role: true } },
          device: { select: { id: true, deviceName: true, deviceCode: true } }
        },
        orderBy: { createdAt: 'desc' },
        take: limit
      });

      res.status(200).json({ logs });
    })
  );

  return router;
}

module.exports = { createAuditRouter };
