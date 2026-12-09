/**
 * Middleware para homologar respuestas exitosas y de error en toda la API
 */
const responseHandler = (req, res, next) => {
  /**
   * Envía una respuesta exitosa estandarizada
   * @param {any} data - Datos devueltos
   * @param {string} message - Mensaje informativo
   * @param {number} statusCode - Código de estado HTTP (por defecto 200)
   */
  res.success = (data = null, message = 'Operación realizada con éxito', statusCode = 200) => {
    return res.status(statusCode).json({
      success: true,
      message,
      data
    });
  };

  /**
   * Envía una respuesta de error estandarizada
   * @param {string} message - Mensaje descriptivo del error
   * @param {number} statusCode - Código HTTP de error (400, 404, 500, etc.)
   * @param {string} errorCode - Código interno de error (e.g. 'NOT_FOUND', 'VALIDATION_ERROR')
   * @param {any} details - Información técnica adicional (opcional)
   */
  res.error = (message = 'Error interno en el servidor', statusCode = 500, errorCode = 'INTERNAL_ERROR', details = null) => {
    return res.status(statusCode).json({
      success: false,
      error: {
        code: errorCode,
        statusCode,
        message,
        details
      }
    });
  };

  next();
};

module.exports = responseHandler;
