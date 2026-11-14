const express = require('express');
const multer = require('multer');
const { AppError, asyncHandler } = require('../../lib/errors');
const { requireRole } = require('../../middleware/rbac');

function createUploadsRouter({ storage, authMiddleware, writableMiddleware }) {
  const router = express.Router();
  const upload = multer({
    storage: multer.memoryStorage(),
    limits: { fileSize: 5 * 1024 * 1024 }
  });

  router.post(
    '/',
    authMiddleware,
    writableMiddleware,
    requireRole('owner', 'manager'),
    (req, res, next) => {
      upload.single('file')(req, res, (err) => {
        if (err && err.code === 'LIMIT_FILE_SIZE') {
          return next(new AppError(400, 'FILE_TOO_LARGE', 'Ukuran berkas maksimal 5 MB.'));
        }
        return next(err);
      });
    },
    asyncHandler(async (req, res) => {
      if (!req.file) {
        throw new AppError(400, 'FILE_REQUIRED', 'Berkas gambar wajib diunggah.');
      }

      const saved = await storage.saveFile({
        buffer: req.file.buffer,
        mimeType: req.file.mimetype,
        folder: req.body && req.body.folder ? String(req.body.folder) : 'products'
      });

      res.status(201).json(saved);
    })
  );

  return router;
}

module.exports = { createUploadsRouter };
