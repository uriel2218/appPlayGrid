/**
 * Middleware global de captura y homologación de errores descontrolados
 */
const errorHandler = (err, req, res, next) => {
  console.error('[API ERROR]:', err);

  // Error de sintaxis JSON en la petición
  if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
    return res.status(400).json({
      success: false,
      error: {
        code: 'INVALID_JSON',
        statusCode: 400,
        message: 'El cuerpo de la petición contiene un JSON inválido',
        details: err.message
      }
    });
  }

  // Respuesta por defecto si ocurre una excepción no capturada
  const statusCode = err.statusCode || 500;
  const message = err.message || 'Ha ocurrido un error inesperado en el servidor';
  const errorCode = err.code || 'INTERNAL_SERVER_ERROR';

  return res.status(statusCode).json({
    success: false,
    error: {
      code: errorCode,
      statusCode,
      message,
      details: process.env.NODE_ENV === 'development' ? err.stack : null
    }
  });
};

module.exports = errorHandler;
