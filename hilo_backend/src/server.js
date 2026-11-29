require('dotenv').config();
const express = require('express');
const cors = require('cors');
const gemini = require('./gemini');
const store = require('./store');

const app = express();
app.use(cors());
app.use(express.json({ limit: '2mb' }));

// ---------- Límite simple de peticiones por dispositivo/IP ----------
function rateLimit(max, windowMs) {
  const hits = new Map();
  return (req, res, next) => {
    const id = req.get('x-device-token') || req.ip;
    const now = Date.now();
    const list = (hits.get(id) || []).filter((t) => now - t < windowMs);
    if (list.length >= max) {
      return res.status(429).json({ error: 'Vas muy rápido. Espera un momento e inténtalo de nuevo.' });
    }
    list.push(now);
    hits.set(id, list);
    next();
  };
}

// Cada dispositivo manda su token (sin contraseñas tradicionales)
function requireToken(req, res, next) {
  const token = req.get('x-device-token');
  if (!token || token.length < 16 || token.length > 200) {
    return res.status(401).json({ error: 'Falta la llave de acceso del dispositivo.' });
  }
  req.deviceToken = token;
  next();
}

const wrap = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

app.get('/api/health', (req, res) => res.json({ ok: true, app: 'Hilo', time: new Date().toISOString() }));

app.use('/api', requireToken);

app.post('/api/chat', rateLimit(30, 60000), wrap(async (req, res) => {
  const { message, profile, history } = req.body || {};
  if (typeof message !== 'string' || !message.trim()) {
    return res.status(400).json({ error: 'Escribe tu duda para poder ayudarte.' });
  }
  res.json(await gemini.chat({ message, profile, history }));
}));

app.post('/api/tutorial', rateLimit(15, 60000), wrap(async (req, res) => {
  const { topic, profile } = req.body || {};
  if (typeof topic !== 'string' || !topic.trim()) {
    return res.status(400).json({ error: 'Dime de qué quieres el tutorial.' });
  }
  res.json(await gemini.tutorial({ topic, profile }));
}));

app.post('/api/profile', rateLimit(15, 60000), wrap(async (req, res) => {
  const { text, profile } = req.body || {};
  if (typeof text !== 'string' || !text.trim()) {
    return res.status(400).json({ error: 'Dime qué dato quieres cambiar.' });
  }
  res.json({ profile: await gemini.updateProfile({ text, profile }) });
}));

// ---------- Migración a otro teléfono (código QR) ----------
app.post('/api/transfer', rateLimit(10, 60000), wrap(async (req, res) => {
  const { data } = req.body || {};
  if (!data || typeof data !== 'object') return res.status(400).json({ error: 'No hay datos para transferir.' });
  const code = await store.createTransfer(data);
  res.json({ code, expiresInMinutes: 10 });
}));

app.get('/api/transfer/:code', rateLimit(10, 60000), wrap(async (req, res) => {
  const code = String(req.params.code || '').toUpperCase().replace(/[^A-Z0-9]/g, '');
  const data = await store.consumeTransfer(code);
  if (!data) return res.status(404).json({ error: 'El código no existe, ya se usó o ya venció.' });
  res.json({ data });
}));

// ---------- Respaldo ligero en la nube ----------
app.put('/api/backup', rateLimit(10, 60000), wrap(async (req, res) => {
  const { data } = req.body || {};
  if (!data || typeof data !== 'object') return res.status(400).json({ error: 'No hay datos para respaldar.' });
  await store.saveBackup(req.deviceToken, data);
  res.json({ ok: true });
}));

app.get('/api/backup', rateLimit(10, 60000), wrap(async (req, res) => {
  const data = await store.getBackup(req.deviceToken);
  if (!data) return res.status(404).json({ error: 'Todavía no hay respaldo para este teléfono.' });
  res.json({ data });
}));

// ---------- Errores ----------
app.use((req, res) => res.status(404).json({ error: 'Ruta no encontrada.' }));
app.use((err, req, res, next) => {
  const status = err.status || 500;
  if (status >= 500) console.error(err);
  res.status(status).json({ error: status < 500 || err.message ? err.message : 'Algo salió mal.' });
});

const PORT = process.env.PORT || 3000;
store
  .init()
  .catch((e) => console.error('No se pudo iniciar PostgreSQL, se usará memoria:', e.message))
  .finally(() => {
    app.listen(PORT, '0.0.0.0', () => console.log(`Hilo backend escuchando en http://localhost:${PORT}`));
  });
