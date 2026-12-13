import express from 'express';
import sqlite3 from 'sqlite3';
import path from 'path';
import fs from 'fs';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const app = express();

const dataDir = path.join(__dirname, 'data');
if (!fs.existsSync(dataDir)) fs.mkdirSync(dataDir);

const db = new sqlite3.Database(path.join(dataDir, 'database.sqlite'));

app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

db.serialize(() => {
  db.run(`CREATE TABLE IF NOT EXISTS orders (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, qty INTEGER, status TEXT)`);
});

app.get('/api/orders', (req, res) => {
  db.all("SELECT * FROM orders", [], (err, rows) => {
    res.json({ orders: rows || [] });
  });
});

app.post('/api/orders', (req, res) => {
  const { title, qty } = req.body;
  db.run("INSERT INTO orders (title, qty, status) VALUES (?, ?, 'DRAFT')", [title, qty], function(err) {
    res.json({ id: this.lastID, title, qty, status: 'DRAFT' });
  });
});

const PORT = process.env.PORT || 80;
app.listen(PORT, () => {
  console.log(`NexusFlow запущен на порту ${PORT}`);
});
