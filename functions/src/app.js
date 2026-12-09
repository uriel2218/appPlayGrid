const express = require('express');
const cors = require('cors');
const swaggerUi = require('swagger-ui-express');

const responseHandler = require('./middleware/responseHandler');
const errorHandler = require('./middleware/errorHandler');
const swaggerDocument = require('./swaggerSpec');

const productosRouter = require('./routes/productos');
const artesanosRouter = require('./routes/artesanos');
const transaccionesRouter = require('./routes/transacciones');
const ventasRouter = require('./routes/ventas');

const app = express();

// Middleware base
app.use(cors({ origin: true }));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(responseHandler);

// Endpoint raw Swagger JSON
app.get('/swagger.json', (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  return res.send(swaggerDocument);
});

// Endpoint interactivo Swagger UI
app.use('/docs', swaggerUi.serve, swaggerUi.setup(swaggerDocument));

// Estado/Healthcheck de la API
app.get('/', (req, res) => {
  return res.success(
    {
      servicio: 'PlayGrid Cloud Functions API',
      version: '1.0.0',
      documentacion: '/docs',
      rutasDisponibles: [
        '/productos',
        '/artesanos',
        '/transacciones',
        '/ventas'
      ]
    },
    'API REST de Firestore activa y funcionando correctamente'
  );
});

// Rutas principales CRUD por colección
app.use('/productos', productosRouter);
app.use('/artesanos', artesanosRouter);
app.use('/transacciones', transaccionesRouter);
app.use('/ventas', ventasRouter);

// Manejador de rutas no encontradas (404)
app.use((req, res) => {
  return res.error(`La ruta '${req.originalUrl}' no existe en la API`, 404, 'ROUTE_NOT_FOUND');
});

// Manejador global de errores
app.use(errorHandler);

module.exports = app;
