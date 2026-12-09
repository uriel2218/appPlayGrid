const express = require('express');
const router = express.Router();
const {
  getAllDocuments,
  getDocumentById,
  createDocument,
  updateDocument,
  deleteDocument
} = require('../utils/firestoreHelper');

const COLLECTION = 'ventas';

// GET /api/ventas - Obtener todas las ventas
router.get('/', async (req, res, next) => {
  try {
    const ventas = await getAllDocuments(COLLECTION);
    return res.success(ventas, 'Lista de ventas obtenida correctamente');
  } catch (error) {
    next(error);
  }
});

// GET /api/ventas/:id - Obtener una venta por ID
router.get('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const venta = await getDocumentById(COLLECTION, id);
    if (!venta) {
      return res.error(`La venta con ID '${id}' no existe`, 404, 'SALE_NOT_FOUND');
    }
    return res.success(venta, 'Venta obtenida correctamente');
  } catch (error) {
    next(error);
  }
});

// POST /api/ventas - Registrar una venta
router.post('/', async (req, res, next) => {
  try {
    const { clienteId, artesanoId, productos, total, estadoVenta, direccionEnvio } = req.body;

    if (!clienteId || !productos || !Array.isArray(productos) || productos.length === 0 || total === undefined) {
      return res.error('Los campos "clienteId", "productos" (arreglo no vacío) y "total" son obligatorios', 400, 'VALIDATION_ERROR');
    }

    if (typeof total !== 'number' || total <= 0) {
      return res.error('El campo "total" debe ser un número positivo', 400, 'INVALID_TOTAL');
    }

    const nuevaVenta = {
      clienteId,
      artesanoId: artesanoId || null,
      productos,
      total,
      estadoVenta: estadoVenta || 'PENDIENTE',
      direccionEnvio: direccionEnvio || ''
    };

    const creada = await createDocument(COLLECTION, nuevaVenta);
    return res.success(creada, 'Venta registrada exitosamente', 201);
  } catch (error) {
    next(error);
  }
});

// PUT /api/ventas/:id - Actualizar una venta
router.put('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const data = req.body;

    if (!data || Object.keys(data).length === 0) {
      return res.error('Debe enviar campos para actualizar', 400, 'EMPTY_BODY');
    }

    if (data.total !== undefined && (typeof data.total !== 'number' || data.total <= 0)) {
      return res.error('El campo "total" debe ser un número positivo', 400, 'INVALID_TOTAL');
    }

    const actualizada = await updateDocument(COLLECTION, id, data);
    if (!actualizada) {
      return res.error(`La venta con ID '${id}' no existe para actualizar`, 404, 'SALE_NOT_FOUND');
    }

    return res.success(actualizada, 'Venta actualizada correctamente');
  } catch (error) {
    next(error);
  }
});

// DELETE /api/ventas/:id - Eliminar una venta
router.delete('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const eliminada = await deleteDocument(COLLECTION, id);
    if (!eliminada) {
      return res.error(`La venta con ID '${id}' no existe para eliminar`, 404, 'SALE_NOT_FOUND');
    }
    return res.success({ id }, 'Venta eliminada correctamente');
  } catch (error) {
    next(error);
  }
});

module.exports = router;
