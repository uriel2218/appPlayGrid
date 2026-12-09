const express = require('express');
const { admin, db } = require('../config/firebase');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();
const COLLECTION = 'users';

function normalizeProfile(uid, emailFallback, data = {}) {
  return {
    id: data.id || uid,
    name: data.name || '',
    email: data.email || emailFallback || '',
    last_name: data.last_name || data.lastName || '',
    user_name: data.user_name || data.userName || '',
    phone: data.phone || '',
    born_date: data.born_date || data.bornDate || '',
    genre: data.genre || 'male'
  };
}

// GET /users/me - Obtiene el perfil del usuario autenticado
router.get('/me', authMiddleware, async (req, res, next) => {
  try {
    const doc = await db.collection(COLLECTION).doc(req.user.uid).get();
    if (!doc.exists) {
      return res.status(404).json({
        code: 'not_found',
        message: 'Perfil de usuario no encontrado.'
      });
    }
    return res.status(200).json(normalizeProfile(req.user.uid, req.user.email, doc.data()));
  } catch (err) {
    return next(err);
  }
});

// PUT /users/me - Crea o actualiza el perfil del usuario autenticado
router.put('/me', authMiddleware, async (req, res, next) => {
  try {
    const body = req.body || {};
    const name = String(body.name || '').trim();
    const lastName = String(body.last_name || body.lastName || '').trim();
    const userName = String(body.user_name || body.userName || '').trim();
    const phone = String(body.phone || '').trim();
    const bornDate = String(body.born_date || body.bornDate || '').trim();
    const genre = body.genre === 'female' ? 'female' : 'male';
    const email = String(body.email || req.user.email || '').trim();

    if (!name || !lastName || !userName) {
      return res.status(400).json({
        code: 'invalid_body',
        message: 'Se requieren los campos name, last_name y user_name.'
      });
    }

    const profile = {
      id: req.user.uid,
      name,
      email,
      last_name: lastName,
      user_name: userName,
      phone,
      born_date: bornDate,
      genre,
      updated_at: admin.firestore.FieldValue.serverTimestamp()
    };

    await db.collection(COLLECTION).doc(req.user.uid).set(profile, { merge: true });

    return res.status(200).json(normalizeProfile(req.user.uid, email, profile));
  } catch (err) {
    return next(err);
  }
});

module.exports = router;
