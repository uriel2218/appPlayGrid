const express = require('express');
const { db } = require('../config/firebase');
const authMiddleware = require('../middleware/authMiddleware');
const { SEED_GAMES } = require('../data/seedGames');

const router = express.Router();
const COLLECTION = 'games';

async function seedGamesCollection(force = false) {
  const existing = await db.collection(COLLECTION).limit(1).get();
  if (!existing.empty && !force) {
    return { seeded: false, count: 0 };
  }

  const batch = db.batch();
  for (const game of SEED_GAMES) {
    const ref = db.collection(COLLECTION).doc(game.id);
    batch.set(ref, game, { merge: true });
  }
  await batch.commit();
  return { seeded: true, count: SEED_GAMES.length };
}

function normalizeGame(doc) {
  const data = doc.data() || {};
  return {
    id: data.id || doc.id,
    title: data.title || '',
    platform: data.platform || 'PC',
    genre: data.genre || 'Acción',
    price: Number(data.price || 0),
    discount_percent: data.discount_percent ?? null,
    rating: Number(data.rating || 0),
    symbol_name: data.symbol_name || 'gamecontroller.fill',
    is_featured: Boolean(data.is_featured),
    summary: data.summary || ''
  };
}

// GET /games - Lista videojuegos almacenados en Firestore
router.get('/', async (req, res, next) => {
  try {
    let snapshot = await db.collection(COLLECTION).get();

    // Auto-poblar catálogo inicial si la colección está vacía
    if (snapshot.empty) {
      await seedGamesCollection(false);
      snapshot = await db.collection(COLLECTION).get();
    }

    let games = snapshot.docs.map(normalizeGame);

    const { genre, platform, featured, q } = req.query;
    if (genre) {
      games = games.filter((g) => g.genre.toLowerCase() === String(genre).toLowerCase());
    }
    if (platform) {
      games = games.filter((g) => g.platform.toLowerCase() === String(platform).toLowerCase());
    }
    if (featured === 'true') {
      games = games.filter((g) => g.is_featured);
    }
    if (q) {
      const needle = String(q).toLowerCase().trim();
      games = games.filter(
        (g) =>
          g.title.toLowerCase().includes(needle) ||
          g.summary.toLowerCase().includes(needle)
      );
    }

    games.sort((a, b) => Number(b.is_featured) - Number(a.is_featured) || a.title.localeCompare(b.title));
    return res.status(200).json(games);
  } catch (err) {
    return next(err);
  }
});

// POST /games/seed - Poblar catálogo inicial en Firestore
router.post('/seed', async (req, res, next) => {
  try {
    const force = req.query.force === 'true' || req.body?.force === true;
    const result = await seedGamesCollection(force);
    return res.status(200).json({
      message: result.seeded
        ? `Catálogo poblado con ${result.count} videojuegos.`
        : 'La colección de videojuegos ya tiene datos.',
      ...result
    });
  } catch (err) {
    return next(err);
  }
});

// GET /games/:id - Obtener un videojuego por ID
router.get('/:id', async (req, res, next) => {
  try {
    const doc = await db.collection(COLLECTION).doc(req.params.id).get();
    if (!doc.exists) {
      return res.status(404).json({
        code: 'not_found',
        message: 'Videojuego no encontrado.'
      });
    }
    return res.status(200).json(normalizeGame(doc));
  } catch (err) {
    return next(err);
  }
});

// POST /games - Crear o actualizar un videojuego (requiere autenticación)
router.post('/', authMiddleware, async (req, res, next) => {
  try {
    const body = req.body || {};
    if (!body.title || typeof body.price !== 'number') {
      return res.status(400).json({
        code: 'invalid_body',
        message: 'Se requieren los campos title y price (numérico).'
      });
    }

    const docRef = body.id ? db.collection(COLLECTION).doc(String(body.id)) : db.collection(COLLECTION).doc();
    const game = {
      id: docRef.id,
      title: String(body.title),
      platform: String(body.platform || 'PC'),
      genre: String(body.genre || 'Acción'),
      price: Number(body.price),
      discount_percent: body.discount_percent != null ? Number(body.discount_percent) : null,
      rating: Number(body.rating || 4.5),
      symbol_name: String(body.symbol_name || 'gamecontroller.fill'),
      is_featured: Boolean(body.is_featured),
      summary: String(body.summary || '')
    };

    await docRef.set(game, { merge: true });
    return res.status(201).json(game);
  } catch (err) {
    return next(err);
  }
});

module.exports = router;
