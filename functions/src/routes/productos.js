const express = require('express');
const router = express.Router();
const {
  getAllDocuments,
  getDocumentById,
  createDocument,
  updateDocument,
  deleteDocument
} = require('../utils/firestoreHelper');

const COLLECTION = 'productos';

// GET /api/productos - Obtener todos los productos
router.get('/', async (req, res, next) => {
  try {
    const productos = await getAllDocuments(COLLECTION);
    return res.success(productos, 'Lista de productos obtenida correctamente');
  } catch (error) {
    next(error);
  }
});

// GET /api/productos/:id - Obtener un producto por ID
router.get('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const producto = await getDocumentById(COLLECTION, id);
    if (!producto) {
      return res.error(`El producto con ID '${id}' no existe`, 404, 'PRODUCT_NOT_FOUND');
    }
    return res.success(producto, 'Producto obtenido correctamente');
  } catch (error) {
    next(error);
  }
});

// POST /api/productos - Crear un producto
router.post('/', async (req, res, next) => {
  try {
    const { nombre, descripcion, precio, stock, categoria, artesanoId, imagenUrl } = req.body;

    if (!nombre || precio === undefined) {
      return res.error('Los campos "nombre" y "precio" son obligatorios', 400, 'VALIDATION_ERROR');
    }

    if (typeof precio !== 'number' || precio < 0) {
      return res.error('El campo "precio" debe ser un número mayor o igual a 0', 400, 'INVALID_PRICE');
    }

    const nuevoProducto = {
      nombre,
      descripcion: descripcion || '',
      precio,
      stock: typeof stock === 'number' ? stock : 0,
      categoria: categoria || 'General',
      artesanoId: artesanoId || null,
      imagenUrl: imagenUrl || ''
    };

    const creado = await createDocument(COLLECTION, nuevoProducto);
    return res.success(creado, 'Producto creado exitosamente', 201);
  } catch (error) {
    next(error);
  }
});

// PUT /api/productos/:id - Actualizar un producto
router.put('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const data = req.body;

    if (!data || Object.keys(data).length === 0) {
      return res.error('Debe enviar campos para actualizar', 400, 'EMPTY_BODY');
    }

    if (data.precio !== undefined && (typeof data.precio !== 'number' || data.precio < 0)) {
      return res.error('El campo "precio" debe ser un número válido >= 0', 400, 'INVALID_PRICE');
    }

    const actualizado = await updateDocument(COLLECTION, id, data);
    if (!actualizado) {
      return res.error(`El producto con ID '${id}' no existe para actualizar`, 404, 'PRODUCT_NOT_FOUND');
    }

    return res.success(actualizado, 'Producto actualizado correctamente');
  } catch (error) {
    next(error);
  }
});

// DELETE /api/productos/:id - Eliminar un producto
router.delete('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const eliminado = await deleteDocument(COLLECTION, id);
    if (!eliminado) {
      return res.error(`El producto con ID '${id}' no existe para eliminar`, 404, 'PRODUCT_NOT_FOUND');
    }
    return res.success({ id }, 'Producto eliminado correctamente');
  } catch (error) {
    next(error);
  }
});

module.exports = router;
