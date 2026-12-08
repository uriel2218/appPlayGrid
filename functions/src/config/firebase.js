const admin = require('firebase-admin');

// Inicializa Firebase Admin SDK si no ha sido inicializado antes
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

// Configuración opcional para ignorar campos undefined
db.settings({ ignoreUndefinedProperties: true });

module.exports = {
  admin,
  db
};
