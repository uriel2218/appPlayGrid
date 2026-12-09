const errorHandler = (err, req, res, next) => {
  console.error('[PlayGrid API ERROR]:', err);

  if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
    return res.status(400).json({
      code: 'invalid_body',
      message: 'El cuerpo de la petición contiene un JSON inválido.'
    });
  }

  const statusCode = err.statusCode || 500;
  const code = err.code || 'internal_error';
  const message = err.message || 'Error interno en el servidor de PlayGrid.';

  return res.status(statusCode).json({ code, message });
};

module.exports = errorHandler;
