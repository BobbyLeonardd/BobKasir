const { AppError } = require('../lib/errors');

function validate(schema, source = 'body') {
  return function validateMiddleware(req, _res, next) {
    const parsed = schema.safeParse(req[source]);
    if (!parsed.success) {
      return next(
        new AppError(400, 'VALIDATION_ERROR', 'Data permintaan tidak valid.', {
          issues: parsed.error.issues.map((i) => ({ path: i.path.join('.'), message: i.message }))
        })
      );
    }
    req[source] = parsed.data;
    return next();
  };
}

module.exports = { validate };
