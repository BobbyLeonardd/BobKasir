class AppError extends Error {
  constructor(status, code, message, details = undefined) {
    super(message);
    this.name = 'AppError';
    this.status = status;
    this.code = code;
    this.details = details;
  }
}

function asyncHandler(fn) {
  return function wrappedHandler(req, res, next) {
    Promise.resolve(fn(req, res, next)).catch(next);
  };
}

function errorMiddleware(err, _req, res, _next) {
  if (err instanceof AppError) {
    return res.status(err.status).json({
      error: {
        code: err.code,
        message: err.message,
        ...(err.details !== undefined ? { details: err.details } : {})
      }
    });
  }

  if (err && err.type === 'entity.parse.failed') {
    return res.status(400).json({
      error: {
        code: 'INVALID_JSON',
        message: 'Format JSON tidak valid.'
      }
    });
  }

  if (err && err.code === 'P2002') {
    return res.status(409).json({
      error: { code: 'CONFLICT', message: 'Data duplikat sudah terdaftar.' }
    });
  }
  if (err && err.code === 'P2003') {
    return res.status(400).json({
      error: { code: 'INVALID_REFERENCE', message: 'Referensi data tidak valid atau masih digunakan.' }
    });
  }
  if (err && err.code === 'P2023') {
    return res.status(400).json({
      error: { code: 'INVALID_ID', message: 'Format ID tidak valid.' }
    });
  }
  if (err && err.code === 'P2025') {
    return res.status(404).json({
      error: { code: 'NOT_FOUND', message: 'Data tidak ditemukan.' }
    });
  }

  console.error(err);
  return res.status(500).json({
    error: {
      code: 'INTERNAL_ERROR',
      message: 'Terjadi kesalahan pada server.'
    }
  });
}

module.exports = { AppError, asyncHandler, errorMiddleware };
