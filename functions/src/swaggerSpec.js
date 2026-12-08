const swaggerDocument = {
  openapi: '3.0.3',
  info: {
    title: 'PlayGrid Firebase Cloud Functions API',
    version: '1.0.0',
    description: 'API RESTful homologada desplegada en Firebase Cloud Functions para administración de Firestore (Productos, Artesanos, Transacciones y Ventas).'
  },
  servers: [
    {
      url: 'http://localhost:5001/playgrid-f16fa/us-central1/api',
      description: 'Servidor Local (Firebase Emulator)'
    },
    {
      url: 'https://us-central1-playgrid-f16fa.cloudfunctions.net/api',
      description: 'Servidor de Producción (Firebase Cloud Functions)'
    }
  ],
  paths: {
    '/productos': {
      get: {
        summary: 'Obtener todos los productos',
        tags: ['Productos'],
        responses: {
          '200': {
            description: 'Lista de productos',
            content: { 'application/json': { schema: { $ref: '#/components/schemas/SuccessResponse' } } }
          }
        }
      },
      post: {
        summary: 'Crear un producto',
        tags: ['Productos'],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: { $ref: '#/components/schemas/ProductoInput' }
            }
          }
        },
        responses: {
          '201': { description: 'Producto creado' },
          '400': { description: 'Error de validación' }
        }
      }
    },
    '/productos/{id}': {
      get: {
        summary: 'Obtener producto por ID',
        tags: ['Productos'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: {
          '200': { description: 'Producto encontrado' },
          '404': { description: 'Producto no encontrado' }
        }
      },
      put: {
        summary: 'Actualizar producto por ID',
        tags: ['Productos'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: { 'application/json': { schema: { $ref: '#/components/schemas/ProductoInput' } } }
        },
        responses: {
          '200': { description: 'Producto actualizado' },
          '404': { description: 'Producto no encontrado' }
        }
      },
      delete: {
        summary: 'Eliminar producto por ID',
        tags: ['Productos'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: {
          '200': { description: 'Producto eliminado' },
          '404': { description: 'Producto no encontrado' }
        }
      }
    },
    '/artesanos': {
      get: {
        summary: 'Obtener todos los artesanos',
        tags: ['Artesanos'],
        responses: {
          '200': { description: 'Lista de artesanos' }
        }
      },
      post: {
        summary: 'Crear un artesano',
        tags: ['Artesanos'],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: { $ref: '#/components/schemas/ArtesanoInput' }
            }
          }
        },
        responses: {
          '201': { description: 'Artesano creado' },
          '400': { description: 'Error de validación' }
        }
      }
    },
    '/artesanos/{id}': {
      get: {
        summary: 'Obtener artesano por ID',
        tags: ['Artesanos'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: {
          '200': { description: 'Artesano encontrado' },
          '404': { description: 'Artesano no encontrado' }
        }
      },
      put: {
        summary: 'Actualizar artesano por ID',
        tags: ['Artesanos'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: { 'application/json': { schema: { $ref: '#/components/schemas/ArtesanoInput' } } }
        },
        responses: {
          '200': { description: 'Artesano actualizado' },
          '404': { description: 'Artesano no encontrado' }
        }
      },
      delete: {
        summary: 'Eliminar artesano por ID',
        tags: ['Artesanos'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: {
          '200': { description: 'Artesano eliminado' },
          '404': { description: 'Artesano no encontrado' }
        }
      }
    },
    '/transacciones': {
      get: {
        summary: 'Obtener todas las transacciones',
        tags: ['Transacciones'],
        responses: {
          '200': { description: 'Lista de transacciones' }
        }
      },
      post: {
        summary: 'Registrar transacción',
        tags: ['Transacciones'],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: { $ref: '#/components/schemas/TransaccionInput' }
            }
          }
        },
        responses: {
          '201': { description: 'Transacción registrada' }
        }
      }
    },
    '/transacciones/{id}': {
      get: {
        summary: 'Obtener transacción por ID',
        tags: ['Transacciones'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: {
          '200': { description: 'Transacción encontrada' },
          '404': { description: 'Transacción no encontrada' }
        }
      },
      put: {
        summary: 'Actualizar transacción por ID',
        tags: ['Transacciones'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: { 'application/json': { schema: { $ref: '#/components/schemas/TransaccionInput' } } }
        },
        responses: {
          '200': { description: 'Transacción actualizada' }
        }
      },
      delete: {
        summary: 'Eliminar transacción por ID',
        tags: ['Transacciones'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: {
          '200': { description: 'Transacción eliminada' }
        }
      }
    },
    '/ventas': {
      get: {
        summary: 'Obtener todas las ventas',
        tags: ['Ventas'],
        responses: {
          '200': { description: 'Lista de ventas' }
        }
      },
      post: {
        summary: 'Registrar una venta',
        tags: ['Ventas'],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: { $ref: '#/components/schemas/VentaInput' }
            }
          }
        },
        responses: {
          '201': { description: 'Venta registrada' }
        }
      }
    },
    '/ventas/{id}': {
      get: {
        summary: 'Obtener venta por ID',
        tags: ['Ventas'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: {
          '200': { description: 'Venta encontrada' },
          '404': { description: 'Venta no encontrada' }
        }
      },
      put: {
        summary: 'Actualizar venta por ID',
        tags: ['Ventas'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: { 'application/json': { schema: { $ref: '#/components/schemas/VentaInput' } } }
        },
        responses: {
          '200': { description: 'Venta actualizada' }
        }
      },
      delete: {
        summary: 'Eliminar venta por ID',
        tags: ['Ventas'],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: {
          '200': { description: 'Venta eliminada' }
        }
      }
    }
  },
  components: {
    schemas: {
      SuccessResponse: {
        type: 'object',
        properties: {
          success: { type: 'boolean', example: true },
          message: { type: 'string', example: 'Operación realizada con éxito' },
          data: { type: 'object' }
        }
      },
      ErrorResponse: {
        type: 'object',
        properties: {
          success: { type: 'boolean', example: false },
          error: {
            type: 'object',
            properties: {
              code: { type: 'string', example: 'NOT_FOUND' },
              statusCode: { type: 'integer', example: 404 },
              message: { type: 'string', example: 'El recurso solicitado no existe' },
              details: { type: 'object', nullable: true }
            }
          }
        }
      },
      ProductoInput: {
        type: 'object',
        required: ['nombre', 'precio'],
        properties: {
          nombre: { type: 'string', example: 'Vasija de Barro Artesanal' },
          descripcion: { type: 'string', example: 'Vasija decorativa hecha a mano' },
          precio: { type: 'number', example: 350.50 },
          stock: { type: 'integer', example: 15 },
          categoria: { type: 'string', example: 'Cerámica' },
          artesanoId: { type: 'string', example: 'art_12345' },
          imagenUrl: { type: 'string', example: 'https://ejemplo.com/vasija.jpg' }
        }
      },
      ArtesanoInput: {
        type: 'object',
        required: ['nombre', 'email'],
        properties: {
          nombre: { type: 'string', example: 'María Hernández' },
          email: { type: 'string', example: 'maria@artesanos.com' },
          telefono: { type: 'string', example: '+525551234567' },
          region: { type: 'string', example: 'Oaxaca, México' },
          biografia: { type: 'string', example: 'Maestra alfarera con 20 años de trayectoria' },
          especialidad: { type: 'string', example: 'Barro Negro' },
          activo: { type: 'boolean', example: true }
        }
      },
      TransaccionInput: {
        type: 'object',
        required: ['usuarioId', 'monto', 'metodoPago'],
        properties: {
          usuarioId: { type: 'string', example: 'user_9876' },
          monto: { type: 'number', example: 1200.00 },
          metodoPago: { type: 'string', example: 'Tarjeta de Crédito' },
          estado: { type: 'string', example: 'COMPLETADO' },
          referencia: { type: 'string', example: 'TX-998877' }
        }
      },
      VentaInput: {
        type: 'object',
        required: ['clienteId', 'productos', 'total'],
        properties: {
          clienteId: { type: 'string', example: 'cli_5544' },
          artesanoId: { type: 'string', example: 'art_12345' },
          productos: {
            type: 'array',
            items: {
              type: 'object',
              properties: {
                productoId: { type: 'string', example: 'prod_001' },
                cantidad: { type: 'integer', example: 2 },
                precioUnitario: { type: 'number', example: 350.50 }
              }
            }
          },
          total: { type: 'number', example: 701.00 },
          estadoVenta: { type: 'string', example: 'ENVIADO' },
          direccionEnvio: { type: 'string', example: 'Av. Reforma 123, CDMX' }
        }
      }
    }
  }
};

module.exports = swaggerDocument;
