const { admin } = require('../config/firebase');

async function authMiddleware(req, res, next) {
  const authHeader = req.headers.authorization || '';
  if (!authHeader.startsWith('Bearer ')) {
    return res.status(401).json({
      code: 'unauthorized',
      message: 'Token de autorización faltante o inválido.'
    });
  }

  const idToken = authHeader.slice('Bearer '.length).trim();
  if (!idToken) {
    return res.status(401).json({
      code: 'unauthorized',
      message: 'Token de autorización vacío.'
    });
  }

  try {
    const decoded = await admin.auth().verifyIdToken(idToken);
    req.user = {
      uid: decoded.uid,
      email: decoded.email || '',
      name: decoded.name || ''
    };
    return next();
  } catch (err) {
    const isExpired = err && err.code === 'auth/id-token-expired';
    return res.status(401).json({
      code: isExpired ? 'expired' : 'unauthorized',
      message: isExpired
        ? 'Tu sesión ha expirado. Inicia sesión nuevamente.'
        : 'Token de autenticación inválido.'
    });
  }
}

module.exports = authMiddleware;
