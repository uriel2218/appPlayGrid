# PlayGrid Firebase Cloud Functions API

Estructura de API RESTful HTTP desarrollada para **Firebase Cloud Functions** e integrada con **Google Cloud Firestore**. Ofrece un CRUD completo homologado para las colecciones `productos`, `artesanos`, `transacciones` y `ventas`, además de interfaz interactiva **Swagger UI** y una colección lista para **Postman**.

---

## 📌 Requisito Importante: Plan Blaze en Firebase

Para poder desplegar Firebase Cloud Functions y habilitar peticiones HTTP de entrada o salidas de red externa:
1. Firebase solicitará cambiar la cuenta del proyecto al **Plan Blaze (Pago por uso)**.
2. **Tranquilidad financiera:** Google otorga un margen gratuito mensual muy amplio (**2 millones de invocaciones/mes**, 400,000 GB-segundos de tiempo de cómputo y 5 GB de tráfico de red sin costo). Por lo tanto, para pruebas escolares o de desarrollo el costo total será de **$0.00 USD**. Es un requisito formal de infraestructura de Firebase/Google Cloud para habilitar el motor de Cloud Functions.

---

## 🚀 Guía de Inicio Rápido

### 1. Requisitos Previos
- **Node.js**: Versión 18 o superior.
- **Firebase CLI**: Instalable de forma global ejecutando:
  ```bash
  npm install -g firebase-tools
  ```

### 2. Instalación de Dependencias
Abre la terminal en la carpeta raíz del proyecto y ejecuta:
```bash
cd functions
npm install
```

---

## 💻 Pruebas Locales (Firebase Emulators)

No necesitas desplegar a la nube para probar tus endpoints. Puedes ejecutar el emulador local de Firebase:

1. Inicia los emuladores desde la raíz del proyecto:
   ```bash
   firebase emulators:start
   ```
2. La API estará disponible en la URL local:
   `http://localhost:5001/<TU_PROJECT_ID>/us-central1/api`

---

## 🌐 Despliegue a Producción

1. Inicia sesión en Firebase desde tu terminal:
   ```bash
   firebase login
   ```
2. Asocia tu proyecto de Firebase:
   ```bash
   firebase use <ID_DE_TU_PROYECTO_FIREBASE>
   ```
3. Publica la Cloud Function en la nube:
   ```bash
   firebase deploy --only functions
   ```
4. Al terminar, la terminal te entregará el endpoint público de producción:
   `https://us-central1-<ID_DE_TU_PROYECTO>.cloudfunctions.net/api`

---

## 📖 Documentación Swagger / OpenAPI

La API cuenta con documentación visual interactiva generada con **Swagger UI**:

- **URL Swagger interactiva en navegador:**
  - Local: `http://localhost:5001/<PROYECTO>/us-central1/api/docs`
  - Producción: `https://us-central1-<PROYECTO>.cloudfunctions.net/api/docs`

- **Especificación Swagger JSON pura:**
  - `GET /swagger.json`

---

## 🧪 Pruebas con Postman

En la raíz del proyecto se incluye el archivo:
`PlayGrid_Firebase_API.postman_collection.json`

### Cómo probarlo en Postman:
1. Abre **Postman**.
2. Haz clic en el botón **Import** (Importar) en la esquina superior izquierda.
3. Arrastra o selecciona el archivo `PlayGrid_Firebase_API.postman_collection.json`.
4. En las variables de la colección (**Variables** tab):
   - Modifica `baseUrl` según tu entorno:
     - Local: `http://localhost:5001/playgrid-app/us-central1/api`
     - Producción: `https://us-central1-<PROYECTO>.cloudfunctions.net/api`
5. Ejecuta las peticiones `GET`, `POST`, `PUT`, `DELETE` para **Productos**, **Artesanos**, **Transacciones** y **Ventas**.

---

## 📂 Estructura de Endpoints CRUD

| Colección | Método | Endpoint | Descripción |
| :--- | :--- | :--- | :--- |
| **Productos** | GET | `/productos` | Lista todos los productos |
| | GET | `/productos/:id` | Obtiene un producto por su ID |
| | POST | `/productos` | Crea un producto nuevo |
| | PUT | `/productos/:id` | Actualiza un producto existente |
| | DELETE | `/productos/:id` | Elimina un producto por su ID |
| **Artesanos** | GET | `/artesanos` | Lista todos los artesanos |
| | GET | `/artesanos/:id` | Obtiene un artesano por su ID |
| | POST | `/artesanos` | Registra un artesano |
| | PUT | `/artesanos/:id` | Actualiza datos del artesano |
| | DELETE | `/artesanos/:id` | Elimina un artesano |
| **Transacciones** | GET | `/transacciones` | Lista transacciones registradas |
| | GET | `/transacciones/:id` | Obtiene una transacción por ID |
| | POST | `/transacciones` | Registra una nueva transacción |
| | PUT | `/transacciones/:id` | Actualiza estado o detalles de transacción |
| | DELETE | `/transacciones/:id` | Elimina una transacción |
| **Ventas** | GET | `/ventas` | Lista todas las ventas |
| | GET | `/ventas/:id` | Obtiene detalle de una venta |
| | POST | `/ventas` | Registra una nueva venta |
| | PUT | `/ventas/:id` | Actualiza estado o dirección de envio |
| | DELETE | `/ventas/:id` | Elimina un registro de venta |

---

## 🛡️ Formato de Respuestas Homologado

### Respuesta Exitosa (`200 OK` / `201 Created`):
```json
{
  "success": true,
  "message": "Producto creado exitosamente",
  "data": {
    "id": "abc123xyz",
    "nombre": "Vasija de Barro",
    "precio": 350.5,
    "fechaCreacion": "2026-12-01T12:00:00.000Z"
  }
}
```

### Respuesta de Error Homologada (`400`, `404`, `500`):
```json
{
  "success": false,
  "error": {
    "code": "NOT_FOUND",
    "statusCode": 404,
    "message": "El producto con ID 'abc123xyz' no existe",
    "details": null
  }
}
```
