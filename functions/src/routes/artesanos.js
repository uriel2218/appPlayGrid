const express = require('express');
const router = express.Router();
const {
  getAllDocuments,
  getDocumentById,
  createDocument,
  updateDocument,
  deleteDocument
} = require('../utils/firestoreHelper');

const COLLECTION = 'artesanos';

// GET /api/artesanos - Obtener todos los artesanos
router.get('/', async (req, res, next) => {
  try {
    const artesanos = await getAllDocuments(COLLECTION);
    return res.success(artesanos, 'Lista de artesanos obtenida correctamente');
  } catch (error) {
    next(error);
  }
});

// GET /api/artesanos/:id - Obtener un artesano por ID
router.get('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const artesano = await getDocumentById(COLLECTION, id);
    if (!artesano) {
      return res.error(`El artesano con ID '${id}' no existe`, 404, 'ARTISAN_NOT_FOUND');
    }
    return res.success(artesano, 'Artesano obtenido correctamente');
  } catch (error) {
    next(error);
  }
});

// POST /api/artesanos - Crear un artesano
router.post('/', async (req, res, next) => {
  try {
    const { nombre, email, telefono, region, biografia, especialidad, activo } = req.body;

    if (!nombre || !email) {
      return res.error('Los campos "nombre" y "email" son obligatorios', 400, 'VALIDATION_ERROR');
    }

    const nuevoArtesano = {
      nombre,
      email,
      telefono: telefono || '',
      region: region || '',
      biografia: biografia || '',
      especialidad: especialidad || 'Artesanías generales',
      activo: typeof activo === 'boolean' ? activo : true
    };

    const creado = await createDocument(COLLECTION, nuevoArtesano);
    return res.success(creado, 'Artesano registrado exitosamente', 201);
  } catch (error) {
    next(error);
  }
});

// PUT /api/artesanos/:id - Actualizar un artesano
router.put('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const data = req.body;

    if (!data || Object.keys(data).length === 0) {
      return res.error('Debe enviar campos para actualizar', 400, 'EMPTY_BODY');
    }

    const actualizado = await updateDocument(COLLECTION, id, data);
    if (!actualizado) {
      return res.error(`El artesano con ID '${id}' no existe para actualizar`, 404, 'ARTISAN_NOT_FOUND');
    }

    return res.success(actualizado, 'Artesano actualizado correctamente');
  } catch (error) {
    next(error);
  }
});

// DELETE /api/artesanos/:id - Eliminar un artesano
router.delete('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const eliminado = await deleteDocument(COLLECTION, id);
    if (!eliminado) {
      return res.error(`El artesano con ID '${id}' no existe para eliminar`, 404, 'ARTISAN_NOT_FOUND');
    }
    return res.success({ id }, 'Artesano eliminado correctamente');
  } catch (error) {
    next(error);
  }
});

module.exports = router;
