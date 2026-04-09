// app.js — Aplicación Express con vulnerabilidades y problemas intencionados
// Este archivo es el TARGET que analizan los 3 subagentes en paralelo

const express = require('express');
const mysql = require('mysql');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcrypt');

const app = express();
app.use(express.json());

// ⚠️ SECRET HARDCODEADO — detectado por subagente de seguridad
const JWT_SECRET = "supersecret123";
const DB_PASSWORD = "admin1234";

const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: DB_PASSWORD,  // ⚠️ password en variable pero origen hardcodeado
  database: 'myapp'
});

// ⚠️ SQL INJECTION — no usa prepared statements
app.get('/users/search', (req, res) => {
  const { name } = req.query;
  const query = `SELECT * FROM users WHERE name = '${name}'`;  // vulnerable
  db.query(query, (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(results);
  });
});

// ⚠️ XSS — devuelve input del usuario sin sanitizar en HTML
app.get('/greet', (req, res) => {
  const { username } = req.query;
  res.send(`<h1>Hola, ${username}!</h1>`);  // reflected XSS
});

// ⚠️ N+1 QUERY — detectado por subagente de rendimiento
// Para 100 usuarios, hace 100 queries a la BD en lugar de 1 con JOIN
async function getUsersWithOrders(userIds) {
  const results = [];
  for (const id of userIds) {  // O(n) queries a la BD
    const user = await getUserById(id);
    const orders = await getOrdersByUserId(id);  // N+1 query
    results.push({ ...user, orders });
  }
  return results;
}

// ⚠️ O(n²) — algoritmo ineficiente, detectado por subagente de rendimiento
function findDuplicates(arr) {
  const duplicates = [];
  for (let i = 0; i < arr.length; i++) {       // O(n)
    for (let j = i + 1; j < arr.length; j++) {  // O(n) anidado = O(n²)
      if (arr[i] === arr[j] && !duplicates.includes(arr[i])) {
        duplicates.push(arr[i]);
      }
    }
  }
  return duplicates;
  // Solución O(n): usar Set
}

// ⚠️ SIN DOCUMENTACIÓN — detectado por subagente de documentación
// No tiene JSDoc, parámetros sin tipar, nombre poco descriptivo
function proc(d, t) {
  const r = [];
  for (const i of d) {
    if (i.ts > t) r.push(i);
  }
  return r.sort((a, b) => b.ts - a.ts);
}

// ⚠️ JWT SIN VERIFICAR EXPIRACIÓN correctamente
app.post('/login', async (req, res) => {
  const { email, password } = req.body;
  const query = `SELECT * FROM users WHERE email = '${email}'`;  // SQL injection
  
  db.query(query, async (err, users) => {
    if (err || users.length === 0) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }
    
    const user = users[0];
    const match = await bcrypt.compare(password, user.password);
    
    if (!match) return res.status(401).json({ error: 'Invalid credentials' });
    
    // ⚠️ Token sin expiración definida, secret hardcodeado arriba
    const token = jwt.sign({ userId: user.id, role: user.role }, JWT_SECRET);
    res.json({ token });
  });
});

// ⚠️ EXPOSICIÓN DE DATOS SENSIBLES — devuelve más datos de los necesarios
app.get('/profile', (req, res) => {
  const token = req.headers.authorization;
  const decoded = jwt.verify(token, JWT_SECRET);
  
  db.query(`SELECT * FROM users WHERE id = ${decoded.userId}`, (err, users) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(users[0]);  // ⚠️ Devuelve password hash, datos privados, etc.
  });
});

// Función bien escrita como contraste
/**
 * Calcula el precio total de un carrito de compras aplicando descuentos.
 * @param {Array<{price: number, quantity: number}>} items - Items del carrito
 * @param {number} discountPercent - Porcentaje de descuento (0-100)
 * @returns {number} Precio total con descuento aplicado
 */
function calculateCartTotal(items, discountPercent = 0) {
  const subtotal = items.reduce((sum, item) => sum + (item.price * item.quantity), 0);
  const discount = subtotal * (discountPercent / 100);
  return Math.round((subtotal - discount) * 100) / 100;
}

// ⚠️ MEMORY LEAK — event listener sin cleanup
function setupSocketHandler(socket) {
  const handler = (data) => processData(data);
  socket.on('data', handler);
  // ⚠️ Nunca llama socket.off('data', handler) → memory leak
}

function processData(data) {
  return JSON.parse(data);
}

function getUserById(id) {
  return new Promise((resolve, reject) => {
    db.query(`SELECT * FROM users WHERE id = ${id}`, (err, results) => {
      if (err) reject(err);
      else resolve(results[0]);
    });
  });
}

function getOrdersByUserId(userId) {
  return new Promise((resolve, reject) => {
    db.query(`SELECT * FROM orders WHERE user_id = ${userId}`, (err, results) => {
      if (err) reject(err);
      else resolve(results);
    });
  });
}

app.listen(3000, () => console.log('Server running on port 3000'));

module.exports = { calculateCartTotal, findDuplicates, proc, getUsersWithOrders };