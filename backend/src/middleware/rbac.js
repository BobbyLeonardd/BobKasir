const { AppError } = require('../lib/errors');

function requireRole(...allowedRoles) {
  const allowed = new Set(allowedRoles);
  return function rbacMiddleware(req, _res, next) {
    if (!req.auth || !allowed.has(req.auth.role)) {
      return next(new AppError(403, 'FORBIDDEN', 'Anda tidak memiliki izin untuk aksi ini.'));
    }
    return next();
  };
}

module.exports = { requireRole };
