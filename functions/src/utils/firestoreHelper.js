const { db } = require('../config/firebase');

/**
 * Función genérica para obtener todos los documentos de una colección
 */
const getAllDocuments = async (collectionName) => {
  const snapshot = await db.collection(collectionName).get();
  const docs = [];
  snapshot.forEach(doc => {
    docs.push({
      id: doc.id,
      ...doc.data()
    });
  });
  return docs;
};

/**
 * Función genérica para obtener un documento por su ID
 */
const getDocumentById = async (collectionName, id) => {
  const docRef = db.collection(collectionName).doc(id);
  const doc = await docRef.get();
  if (!doc.exists) {
    return null;
  }
  return {
    id: doc.id,
    ...doc.data()
  };
};

/**
 * Función genérica para crear un documento con timestamps
 */
const createDocument = async (collectionName, data) => {
  const now = new Date().toISOString();
  const payload = {
    ...data,
    fechaCreacion: now,
    fechaActualizacion: now
  };
  const docRef = await db.collection(collectionName).add(payload);
  return {
    id: docRef.id,
    ...payload
  };
};

/**
 * Función genérica para actualizar un documento
 */
const updateDocument = async (collectionName, id, data) => {
  const docRef = db.collection(collectionName).doc(id);
  const doc = await docRef.get();
  if (!doc.exists) {
    return null;
  }
  const payload = {
    ...data,
    fechaActualizacion: new Date().toISOString()
  };
  await docRef.update(payload);
  const updatedDoc = await docRef.get();
  return {
    id: updatedDoc.id,
    ...updatedDoc.data()
  };
};

/**
 * Función genérica para eliminar un documento
 */
const deleteDocument = async (collectionName, id) => {
  const docRef = db.collection(collectionName).doc(id);
  const doc = await docRef.get();
  if (!doc.exists) {
    return false;
  }
  await docRef.delete();
  return true;
};

module.exports = {
  getAllDocuments,
  getDocumentById,
  createDocument,
  updateDocument,
  deleteDocument
};
