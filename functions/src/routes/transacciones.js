const express = require('express');
const router = express.Router();
const {
  getAllDocuments,
  getDocumentById,
  createDocument,
  updateDocument,
  deleteDocument
} = require('../utils/firestoreHelper');

const COLLECTION = 'transacciones';

// GET /api/transacciones - Obtener todas las transacciones
router.get('/', async (req, res, next) => {
  try {
    const transacciones = await getAllDocuments(COLLECTION);
    return res.success(transacciones, 'Lista de transacciones obtenida correctamente');
  } catch (error) {
    next(error);
  }
});

// GET /api/transacciones/:id - Obtener una transacción por ID
router.get('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const transaccion = await getDocumentById(COLLECTION, id);
    if (!transaccion) {
      return res.error(`La transacción con ID '${id}' no existe`, 404, 'TRANSACTION_NOT_FOUND');
    }
    return res.success(transaccion, 'Transacción obtenida correctamente');
  } catch (error) {
    next(error);
  }
});

// POST /api/transacciones - Registrar una transacción
router.post('/', async (req, res, next) => {
  try {
    const { usuarioId, monto, metodoPago, estado, referencia, detalles } = req.body;

    if (!usuarioId || monto === undefined || !metodoPago) {
      return res.error('Los campos "usuarioId", "monto" y "metodoPago" son obligatorios', 400, 'VALIDATION_ERROR');
    }

    if (typeof monto !== 'number' || monto <= 0) {
      return res.error('El campo "monto" debe ser un número mayor a 0', 400, 'INVALID_AMOUNT');
    }

    const nuevaTransaccion = {
      usuarioId,
      monto,
      metodoPago,
      estado: estado || 'COMPLETADO',
      referencia: referencia || `TX-${Date.now()}`,
      detalles: detalles || {}
    };

    const creada = await createDocument(COLLECTION, nuevaTransaccion);
    return res.success(creada, 'Transacción registrada exitosamente', 201);
  } catch (error) {
    next(error);
  }
});

// PUT /api/transacciones/:id - Actualizar una transacción
router.put('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const data = req.body;

    if (!data || Object.keys(data).length === 0) {
      return res.error('Debe enviar campos para actualizar', 400, 'EMPTY_BODY');
    }

    if (data.monto !== undefined && (typeof data.monto !== 'number' || data.monto <= 0)) {
      return res.error('El campo "monto" debe ser un número mayor a 0', 400, 'INVALID_AMOUNT');
    }

    const actualizada = await updateDocument(COLLECTION, id, data);
    if (!actualizada) {
      return res.error(`La transacción con ID '${id}' no existe para actualizar`, 404, 'TRANSACTION_NOT_FOUND');
    }

    return res.success(actualizada, 'Transacción actualizada correctamente');
  } catch (error) {
    next(error);
  }
});

// DELETE /api/transacciones/:id - Eliminar una transacción
router.delete('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const eliminada = await deleteDocument(COLLECTION, id);
    if (!eliminada) {
      return res.error(`La transacción con ID '${id}' no existe para eliminar`, 404, 'TRANSACTION_NOT_FOUND');
    }
    return res.success({ id }, 'Transacción eliminada correctamente');
  } catch (error) {
    next(error);
  }
});

module.exports = router;
