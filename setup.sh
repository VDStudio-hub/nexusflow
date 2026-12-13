#!/bin/bash
mkdir -p server/src apps/web/src/{components,screens,lib}

# ── 1. БЭКЕНД (SERVER) ──
cat > server/package.json << 'EOF'
{
  "name": "nexusflow-api",
  "version": "1.0.0",
  "type": "module",
  "scripts": { "start": "node index.js" },
  "dependencies": {
    "fastify": "^4.28.1",
    "@fastify/cors": "^9.0.1",
    "@fastify/static": "^7.0.4",
    "sqlite3": "^5.1.7"
  }
}
EOF

cat > server/index.js << 'EOF'
import Fastify from 'fastify';
import cors from '@fastify/cors';
import fastifyStatic from '@fastify/static';
import sqlite3 from 'sqlite3';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const app = Fastify({ logger: false });
const db = new sqlite3.Database('/app/data/database.sqlite');

app.register(cors, { origin: '*' });

// Раздача React (фронтенда)
app.register(fastifyStatic, {
  root: path.join(__dirname, 'public'),
  prefix: '/',
});

// Инициализация таблиц
db.serialize(() => {
  db.run(`CREATE TABLE IF NOT EXISTS orders (id INTEGER PRIMARY KEY AUTOINCREMENT, number TEXT, productName TEXT, status TEXT, targetQty INTEGER, doneQty INTEGER, defectQty INTEGER, price REAL)`);
  db.run(`CREATE TABLE IF NOT EXISTS inventory (id INTEGER PRIMARY KEY AUTOINCREMENT, sku TEXT, name TEXT, unit TEXT, stock REAL, price REAL)`);
  db.run(`CREATE TABLE IF NOT EXISTS recipes (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, price REAL, ops TEXT, mats TEXT)`);
});

// --- API ---
app.get('/api/orders', (req, res) => {
  db.all("SELECT * FROM orders ORDER BY id DESC", [], (err, rows) => res.send({ orders: rows || [] }));
});

app.post('/api/orders', (req, res) => {
  const { productName, targetQty, price } = req.body;
  const number = 'ORD-' + Math.floor(Math.random() * 10000);
  db.run("INSERT INTO orders (number, productName, status, targetQty, doneQty, defectQty, price) VALUES (?, ?, 'DRAFT', ?, 0, 0, ?)", 
    [number, productName, targetQty, price], function() { res.send({ ok: true, id: this.lastID }); });
});

app.get('/api/inventory', (req, res) => {
  db.all("SELECT * FROM inventory", [], (err, rows) => res.send({ items: rows || [] }));
});

app.post('/api/inventory', (req, res) => {
  const { sku, name, unit, stock, price } = req.body;
  db.run("INSERT INTO inventory (sku, name, unit, stock, price) VALUES (?, ?, ?, ?, ?)", 
    [sku, name, unit, stock, price], function() { res.send({ ok: true, id: this.lastID }); });
});

app.get('/api/recipes', (req, res) => {
  db.all("SELECT * FROM recipes", [], (err, rows) => res.send({ recipes: rows || [] }));
});

app.post('/api/recipes', (req, res) => {
  const { name, price, ops, mats } = req.body;
  db.run("INSERT INTO recipes (name, price, ops, mats) VALUES (?, ?, ?, ?)", 
    [name, price, JSON.stringify(ops), JSON.stringify(mats)], function() { res.send({ ok: true, id: this.lastID }); });
});

app.listen({ port: 80, host: '0.0.0.0' });
EOF

# ── 2. ФРОНТЕНД (REACT) ──
cat > apps/web/package.json << 'EOF'
{
  "name": "web", "private": true, "version": "0.0.0", "type": "module",
  "scripts": { "dev": "vite", "build": "tsc -b && vite build" },
  "dependencies": { "react": "^18.3.1", "react-dom": "^18.3.1", "lucide-react": "^0.441.0" },
  "devDependencies": { "@types/react": "^18.3.3", "@types/react-dom": "^18.3.0", "@vitejs/plugin-react": "^4.3.1", "autoprefixer": "^10.4.19", "postcss": "^8.4.38", "tailwindcss": "^3.4.4", "typescript": "^5.2.2", "vite": "^5.3.1" }
}
EOF

cat > apps/web/index.html << 'EOF'
<!doctype html>
<html lang="ru">
  <head><meta charset="UTF-8" /><meta name="viewport" content="width=device-width, initial-scale=1.0" /><title>NexusFlow</title><script src="https://cdn.tailwindcss.com"></script></head>
  <body class="bg-[#0b0f17] text-slate-200 font-sans"><div id="root"></div><script type="module" src="/src/main.tsx"></script></body>
</html>
EOF

cat > apps/web/vite.config.ts << 'EOF'
import { defineConfig } from 'vite'; import react from '@vitejs/plugin-react';
export default defineConfig({ plugins: [react()], build: { outDir: '../../server/public' } });
EOF

cat > apps/web/tsconfig.json << 'EOF'
{ "compilerOptions": { "target": "ES2020", "useDefineForClassFields": true, "lib": ["ES2020", "DOM", "DOM.Iterable"], "module": "ESNext", "skipLibCheck": true, "moduleResolution": "bundler", "allowImportingTsExtensions": true, "resolveJsonModule": true, "isolatedModules": true, "noEmit": true, "jsx": "react-jsx", "strict": true }, "include": ["src"] }
EOF

cat > apps/web/src/main.tsx << 'EOF'
import React from 'react'; import ReactDOM from 'react-dom/client'; import App from './App'; import './index.css';
ReactDOM.createRoot(document.getElementById('root')!).render(<React.StrictMode><App /></React.StrictMode>);
EOF

cat > apps/web/src/index.css << 'EOF'
@tailwind base; @tailwind components; @tailwind utilities;
body { background-color: #0b0f17; color: #f1f5f9; }
EOF

cat > apps/web/src/App.tsx << 'EOF'
import { useState, useEffect } from 'react';
import { LayoutDashboard, ClipboardList, Package, BookOpen, User, Plus, Trash2 } from 'lucide-react';

export default function App() {
  const [tab, setTab] = useState('dashboard');
  const [orders, setOrders] = useState<any[]>([]);
  const [inventory, setInventory] = useState<any[]>([]);
  const [recipes, setRecipes] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);

  const [formOrder, setFormOrder] = useState({ productName: '', targetQty: 10, price: 100 });
  const [formInv, setFormInv] = useState({ sku: '', name: '', unit: 'шт', stock: 100, price: 10 });

  const loadData = async () => {
    setLoading(true);
    const [o, i, r] = await Promise.all([
      fetch('/api/orders').then(res => res.json()),
      fetch('/api/inventory').then(res => res.json()),
      fetch('/api/recipes').then(res => res.json()),
    ]);
    setOrders(o.orders);
    setInventory(i.items);
    setRecipes(r.recipes);
    setLoading(false);
  };

  useEffect(() => { loadData(); }, []);

  const addOrder = async () => {
    await fetch('/api/orders', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(formOrder) });
    setFormOrder({ productName: '', targetQty: 10, price: 100 });
    loadData();
  };

  const addInv = async () => {
    await fetch('/api/inventory', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(formInv) });
    setFormInv({ sku: '', name: '', unit: 'шт', stock: 100, price: 10 });
    loadData();
  };

  if (loading) return <div className="flex items-center justify-center h-screen text-slate-500">Загрузка...</div>;

  return (
    <div className="min-h-screen pb-20">
      <header className="sticky top-0 z-10 bg-[#0e1420] border-b border-slate-800 p-4">
        <div className="max-w-2xl mx-auto flex justify-between items-center">
          <div><h1 className="text-sm font-bold text-white">NexusFlow</h1><p className="text-[11px] text-slate-500">Рабочая панель</p></div>
          <div className="text-xs bg-emerald-500/10 text-emerald-400 px-2 py-1 rounded border border-emerald-500/20">ONLINE</div>
        </div>
      </header>

      <main className="max-w-2xl mx-auto p-4 space-y-4">
        {tab === 'dashboard' && (
          <div className="space-y-4">
            <h2 className="text-lg font-bold text-white">Пульт директора</h2>
            <div className="grid grid-cols-2 gap-3">
              <div className="bg-slate-900 border border-slate-800 p-4 rounded-xl">
                <div className="text-[10px] text-slate-500 font-bold uppercase">Всего заказов</div>
                <div className="text-2xl font-bold text-white mt-1">{orders.length}</div>
              </div>
              <div className="bg-slate-900 border border-slate-800 p-4 rounded-xl">
                <div className="text-[10px] text-slate-500 font-bold uppercase">На складе</div>
                <div className="text-2xl font-bold text-white mt-1">{inventory.length} поз.</div>
              </div>
            </div>
          </div>
        )}

        {tab === 'orders' && (
          <div className="space-y-4">
            <h2 className="text-lg font-bold text-white">Заказы</h2>
            <div className="bg-slate-900 border border-slate-800 p-4 rounded-xl space-y-2">
              <input className="w-full bg-slate-950 p-2 rounded border border-slate-800" placeholder="Название" value={formOrder.productName} onChange={e => setFormOrder({...formOrder, productName: e.target.value})} />
              <input className="w-full bg-slate-950 p-2 rounded border border-slate-800" type="number" placeholder="План" value={formOrder.targetQty} onChange={e => setFormOrder({...formOrder, targetQty: +e.target.value})} />
              <button onClick={addOrder} className="w-full bg-blue-600 py-2 rounded text-white font-bold">Создать заказ</button>
            </div>
            {orders.map(o => (
              <div key={o.id} className="bg-slate-900 border border-slate-800 p-3 rounded-xl flex justify-between">
                <div><div className="text-sm font-bold text-white">{o.number} · {o.productName}</div><div className="text-xs text-slate-500">План: {o.targetQty}</div></div>
                <div className="text-xs font-bold text-slate-400">{o.status}</div>
              </div>
            ))}
          </div>
        )}

        {tab === 'inventory' && (
          <div className="space-y-4">
            <h2 className="text-lg font-bold text-white">Склад</h2>
            <div className="bg-slate-900 border border-slate-800 p-4 rounded-xl space-y-2">
              <input className="w-full bg-slate-950 p-2 rounded border border-slate-800" placeholder="SKU" value={formInv.sku} onChange={e => setFormInv({...formInv, sku: e.target.value})} />
              <input className="w-full bg-slate-950 p-2 rounded border border-slate-800" placeholder="Название" value={formInv.name} onChange={e => setFormInv({...formInv, name: e.target.value})} />
              <button onClick={addInv} className="w-full bg-emerald-600 py-2 rounded text-white font-bold">Добавить на склад</button>
            </div>
            {inventory.map(i => (
              <div key={i.id} className="bg-slate-900 border border-slate-800 p-3 rounded-xl flex justify-between">
                <div><div className="text-sm font-bold text-white">{i.name}</div><div className="text-xs text-slate-500">{i.sku}</div></div>
                <div className="text-sm font-bold text-white">{i.stock} {i.unit}</div>
              </div>
            ))}
          </div>
        )}

        {tab === 'recipes' && <h2 className="text-lg font-bold text-white">Рецепты (раздел в разработке)</h2>}
        {tab === 'profile' && <h2 className="text-lg font-bold text-white">Профиль</h2>}
      </main>

      <nav className="fixed bottom-0 w-full bg-[#090d14] border-t border-slate-800">
        <div className="max-w-2xl mx-auto flex justify-around p-2">
          {[{ id: 'dashboard', icon: LayoutDashboard, label: 'Пульт' },{ id: 'orders', icon: ClipboardList, label: 'Заказы' },{ id: 'inventory', icon: Package, label: 'Склад' },{ id: 'recipes', icon: BookOpen, label: 'Рецепты' },{ id: 'profile', icon: User, label: 'Профиль' }].map(t => (
            <button key={t.id} onClick={() => setTab(t.id)} className={`flex flex-col items-center gap-1 p-2 ${tab === t.id ? 'text-blue-400' : 'text-slate-500'}`}>
              <t.icon size={20} /><span className="text-[10px] font-semibold">{t.label}</span>
            </button>
          ))}
        </div>
      </nav>
    </div>
  );
}
EOF
