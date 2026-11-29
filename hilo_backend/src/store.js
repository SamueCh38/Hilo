// Almacenamiento: PostgreSQL si hay DATABASE_URL; si no, memoria (se borra al reiniciar).
const crypto = require('crypto');
const { Pool } = require('pg');

let pool = process.env.DATABASE_URL
  ? new Pool({
      connectionString: process.env.DATABASE_URL,
      ssl: process.env.PGSSL === 'true' ? { rejectUnauthorized: false } : undefined,
    })
  : null;

const memTransfers = new Map(); // code -> { data, expires }
const memBackups = new Map(); // token -> data

const TRANSFER_MINUTES = 10;
const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // sin 0/O/1/I para evitar confusiones

function newCode() {
  const bytes = crypto.randomBytes(8);
  return Array.from(bytes, (b) => ALPHABET[b % ALPHABET.length]).join('');
}

async function init() {
  if (!pool) {
    console.log('PostgreSQL no configurado: usando memoria para códigos QR y respaldos.');
    return;
  }
  try {
    await pool.query(`CREATE TABLE IF NOT EXISTS transfers (
      code TEXT PRIMARY KEY, data JSONB NOT NULL, expires_at TIMESTAMPTZ NOT NULL)`);
    await pool.query(`CREATE TABLE IF NOT EXISTS backups (
      token TEXT PRIMARY KEY, data JSONB NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now())`);
    console.log('PostgreSQL listo.');
  } catch (e) {
    console.error('No se pudo conectar a PostgreSQL, se usará memoria:', e.message);
    pool = null;
  }
}

async function createTransfer(data) {
  const code = newCode();
  if (pool) {
    await pool.query(
      `INSERT INTO transfers(code, data, expires_at) VALUES ($1, $2, now() + ($3 || ' minutes')::interval)`,
      [code, JSON.stringify(data), String(TRANSFER_MINUTES)]
    );
    await pool.query('DELETE FROM transfers WHERE expires_at < now()');
  } else {
    memTransfers.set(code, { data, expires: Date.now() + TRANSFER_MINUTES * 60000 });
    for (const [c, v] of memTransfers) if (v.expires < Date.now()) memTransfers.delete(c);
  }
  return code;
}

// Un código solo sirve una vez: al leerlo se borra.
async function consumeTransfer(code) {
  if (pool) {
    const r = await pool.query(
      'DELETE FROM transfers WHERE code = $1 AND expires_at > now() RETURNING data',
      [code]
    );
    return r.rows[0]?.data ?? null;
  }
  const item = memTransfers.get(code);
  memTransfers.delete(code);
  if (!item || item.expires < Date.now()) return null;
  return item.data;
}

async function saveBackup(token, data) {
  if (pool) {
    await pool.query(
      `INSERT INTO backups(token, data) VALUES ($1, $2)
       ON CONFLICT (token) DO UPDATE SET data = EXCLUDED.data, updated_at = now()`,
      [token, JSON.stringify(data)]
    );
  } else {
    memBackups.set(token, data);
  }
}

async function getBackup(token) {
  if (pool) {
    const r = await pool.query('SELECT data FROM backups WHERE token = $1', [token]);
    return r.rows[0]?.data ?? null;
  }
  return memBackups.get(token) ?? null;
}

module.exports = { init, createTransfer, consumeTransfer, saveBackup, getBackup };
