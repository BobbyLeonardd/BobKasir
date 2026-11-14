const crypto = require('node:crypto');

async function appendSyncChange(
  prisma,
  { storeId, mutationId, entityType, entityId, action, payload, deviceId = null, now = new Date() }
) {
  return prisma.syncChange.create({
    data: {
      storeId,
      mutationId: mutationId || crypto.randomUUID(),
      entityType,
      entityId: String(entityId),
      action,
      payload,
      deviceId,
      createdAt: now
    }
  });
}

module.exports = { appendSyncChange };
