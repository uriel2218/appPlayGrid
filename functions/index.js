const functions = require('firebase-functions');
const app = require('./src/app');

// Exporta la aplicación Express como una Cloud Function de Firebase con el nombre "api"
exports.api = functions.https.onRequest(app);
