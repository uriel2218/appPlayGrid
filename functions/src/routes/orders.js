const express = require('express');
const { admin, db } = require('../config/firebase');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();
const ORDERS_COLLECTION = 'orders';
const GAMES_COLLECTION = 'games';

function computeFinalPrice(price, discountPercent) {
  if (discountPercent == null || discountPercent <= 0) {
    return Number(price);
  }
  return Math.round((Number(price) * (100 - Number(discountPercent))) / 100);
}

function serializeOrder(doc) {
  const data = doc.data() || {};
  let createdAtIso = new Date().toISOString();
  if (data.created_at && typeof data.created_at.toDate === 'function') {
    createdAtIso = data.created_at.toDate().toISOString();
  } else if (typeof data.created_at === 'string') {
    createdAtIso = data.created_at;
  }

  return {
    id: doc.id,
    order_number: data.order_number || `PG-${doc.id.slice(0, 6).toUpperCase()}`,
    user_id: data.user_id || '',
    user_email: data.user_email || '',
    items: Array.isArray(data.items) ? data.items : [],
    subtotal: Number(data.subtotal || 0),
    savings: Number(data.savings || 0),
    total: Number(data.total || 0),
    status: data.status || 'completed',
    created_at: createdAtIso
  };
}

// GET /orders - Historial de compras del usuario autenticado
router.get('/', authMiddleware, async (req, res, next) => {
  try {
    const snapshot = await db
      .collection(ORDERS_COLLECTION)
      .where('user_id', '==', req.user.uid)
      .get();

    const orders = snapshot.docs
      .map(serializeOrder)
      .sort((a, b) => b.created_at.localeCompare(a.created_at));

    return res.status(200).json(orders);
  } catch (err) {
    return next(err);
  }
});

// POST /orders - Registrar compra de videojuegos del carrito
router.post('/', authMiddleware, async (req, res, next) => {
  try {
    const gameIds = Array.isArray(req.body?.game_ids) ? req.body.game_ids : [];
    const uniqueIds = [...new Set(gameIds.map((id) => String(id).trim()).filter(Boolean))];

    if (uniqueIds.length === 0) {
      return res.status(400).json({
        code: 'invalid_body',
        message: 'Debes incluir al menos un videojuego (game_ids) para realizar la compra.'
      });
    }

    const items = [];
    let subtotal = 0;
    let total = 0;

    for (const gameId of uniqueIds) {
      const gameDoc = await db.collection(GAMES_COLLECTION).doc(gameId).get();
      if (!gameDoc.exists) {
        return res.status(404).json({
          code: 'not_found',
          message: `El videojuego '${gameId}' no existe en el catálogo.`
        });
      }
      const g = gameDoc.data();
      const price = Number(g.price || 0);
      const discountPercent = g.discount_percent ?? null;
      const finalPrice = computeFinalPrice(price, discountPercent);

      subtotal += price;
      total += finalPrice;
      items.push({
        game_id: g.id || gameDoc.id,
        title: g.title || '',
        platform: g.platform || 'PC',
        price,
        discount_percent: discountPercent,
        final_price: finalPrice
      });
    }

    const savings = Math.max(0, subtotal - total);
    const orderRef = db.collection(ORDERS_COLLECTION).doc();
    const orderNumber = `PG-${orderRef.id.slice(0, 6).toUpperCase()}`;
    const nowIso = new Date().toISOString();

    const orderDoc = {
      id: orderRef.id,
      order_number: orderNumber,
      user_id: req.user.uid,
      user_email: req.user.email || '',
      items,
      subtotal,
      savings,
      total,
      status: 'completed',
      created_at: admin.firestore.FieldValue.serverTimestamp()
    };

    await orderRef.set(orderDoc);

    return res.status(201).json({
      ...orderDoc,
      created_at: nowIso
    });
  } catch (err) {
    return next(err);
  }
});

module.exports = router;
