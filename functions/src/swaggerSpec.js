module.exports = {
  openapi: '3.0.3',
  info: {
    title: 'PlayGrid Marketplace API',
    version: '1.0.0',
    description: 'API REST en Firebase Cloud Functions + Firestore para el marketplace de videojuegos PlayGrid.'
  },
  servers: [
    {
      url: 'https://us-central1-playgrid-f16fa.cloudfunctions.net/api',
      description: 'Producción (Firebase Cloud Functions)'
    }
  ],
  components: {
    securitySchemes: {
      bearerAuth: {
        type: 'http',
        scheme: 'bearer',
        bearerFormat: 'Firebase ID Token'
      }
    }
  },
  paths: {
    '/games': {
      get: {
        summary: 'Listar catálogo de videojuegos',
        parameters: [
          { name: 'genre', in: 'query', schema: { type: 'string' } },
          { name: 'platform', in: 'query', schema: { type: 'string' } },
          { name: 'featured', in: 'query', schema: { type: 'boolean' } },
          { name: 'q', in: 'query', schema: { type: 'string' } }
        ],
        responses: { 200: { description: 'Lista de videojuegos' } }
      }
    },
    '/games/{id}': {
      get: {
        summary: 'Detalle de un videojuego',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'Videojuego' }, 404: { description: 'No encontrado' } }
      }
    },
    '/games/seed': {
      post: {
        summary: 'Poblar catálogo inicial de videojuegos en Firestore',
        responses: { 200: { description: 'Resultado del seed' } }
      }
    },
    '/users/me': {
      get: {
        summary: 'Obtener perfil del usuario autenticado',
        security: [{ bearerAuth: [] }],
        responses: { 200: { description: 'Perfil del usuario' }, 404: { description: 'No encontrado' } }
      },
      put: {
        summary: 'Crear o actualizar perfil del usuario autenticado',
        security: [{ bearerAuth: [] }],
        responses: { 200: { description: 'Perfil actualizado' } }
      }
    },
    '/orders': {
      get: {
        summary: 'Historial de compras del usuario autenticado',
        security: [{ bearerAuth: [] }],
        responses: { 200: { description: 'Lista de órdenes' } }
      },
      post: {
        summary: 'Crear una nueva compra de videojuegos',
        security: [{ bearerAuth: [] }],
        responses: { 201: { description: 'Orden creada' } }
      }
    }
  }
};
