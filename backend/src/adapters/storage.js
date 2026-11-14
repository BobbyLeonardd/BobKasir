const crypto = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const { S3Client, PutObjectCommand, DeleteObjectCommand } = require('@aws-sdk/client-s3');
const { AppError } = require('../lib/errors');

const ALLOWED_MIME_EXT = {
  'image/jpeg': 'jpg',
  'image/jpg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp'
};

const ALLOWED_FOLDERS = new Set(['products', 'receipts', 'qris', 'avatars']);

function createStorage(cfg) {
  const isS3 = cfg.storage.driver === 's3' && cfg.storage.s3Bucket;
  const s3 = isS3
    ? new S3Client({
        region: cfg.storage.s3Region,
        ...(cfg.storage.s3Endpoint ? { endpoint: cfg.storage.s3Endpoint } : {}),
        credentials: {
          accessKeyId: cfg.storage.s3AccessKeyId,
          secretAccessKey: cfg.storage.s3SecretAccessKey
        }
      })
    : null;

  const localBaseDir = path.resolve(cfg.storage.uploadDir || 'uploads');

  async function saveFile({ buffer, mimeType, folder = 'products' }) {
    const ext = ALLOWED_MIME_EXT[mimeType];
    if (!ext) {
      throw new AppError(400, 'UNSUPPORTED_FILE_TYPE', 'Hanya gambar JPG, PNG, atau WebP yang didukung.');
    }
    const safeFolder = ALLOWED_FOLDERS.has(folder) ? folder : 'products';
    const fileName = `${crypto.randomUUID()}.${ext}`;
    const key = `${safeFolder}/${fileName}`;

    if (isS3) {
      await s3.send(
        new PutObjectCommand({
          Bucket: cfg.storage.s3Bucket,
          Key: key,
          Body: buffer,
          ContentType: mimeType
        })
      );
      const base = cfg.storage.s3PublicBaseUrl.replace(/\/$/, '');
      return { key, url: `${base}/${key}` };
    }

    const targetDir = path.join(localBaseDir, safeFolder);
    fs.mkdirSync(targetDir, { recursive: true });
    const targetPath = path.join(targetDir, fileName);
    fs.writeFileSync(targetPath, buffer);

    const base = cfg.appBaseUrl.replace(/\/$/, '');
    return { key, url: `${base}/uploads/${key}` };
  }

  async function deleteFile(key) {
    if (!key) return;
    if (isS3) {
      await s3.send(new DeleteObjectCommand({ Bucket: cfg.storage.s3Bucket, Key: key }));
      return;
    }
    const resolved = path.resolve(localBaseDir, key);
    if (!resolved.startsWith(localBaseDir + path.sep)) {
      throw new AppError(400, 'INVALID_PATH', 'Path berkas tidak valid.');
    }
    if (fs.existsSync(resolved)) fs.unlinkSync(resolved);
  }

  return { saveFile, deleteFile, localBaseDir };
}

module.exports = { createStorage };
