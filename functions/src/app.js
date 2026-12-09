const express = require('express');
const cors = require('cors');
const swaggerUi = require('swagger-ui-express');

const errorHandler = require('./middleware/errorHandler');
const swaggerDocument = require('./swaggerSpec');

const gamesRouter = require('./routes/games');
const usersRouter = require('./routes/users');
const ordersRouter = require('./routes/orders');

const app = express();

app.use(cors({ origin: true }));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.get('/swagger.json', (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  return res.send(swaggerDocument);
});

app.use('/docs', swaggerUi.serve, swaggerUi.setup(swaggerDocument));

app.get('/', (req, res) => {
  return res.status(200).json({
    service: 'PlayGrid Marketplace API',
    version: '1.0.0',
    docs: '/docs',
    endpoints: ['/games', '/games/:id', '/games/seed', '/users/me', '/orders']
  });
});

app.use('/games', gamesRouter);
app.use('/users', usersRouter);
app.use('/orders', ordersRouter);

app.use((req, res) => {
  return res.status(404).json({
    code: 'not_found',
    message: `La ruta '${req.originalUrl}' no existe en PlayGrid API.`
  });
});

app.use(errorHandler);

module.exports = app;
