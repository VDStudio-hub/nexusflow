#!/bin/bash
mkdir -p apps/web/src/{components,screens,lib}

cat > apps/web/package.json << 'EOF'
{
  "name": "web", "private": true, "version": "0.0.0", "type": "module",
  "scripts": { "dev": "vite", "build": "tsc -b && vite build", "preview": "vite preview" },
  "dependencies": { "react": "^18.3.1", "react-dom": "^18.3.1", "lucide-react": "^0.441.0", "react-router-dom": "^6.26.2" },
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
import { defineConfig } from 'vite'; import react from '@vitejs/plugin-react'; export default defineConfig({ plugins: [react()] });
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

cat > apps/web/src/lib/api.ts << 'EOF'
export const api = {
  get: async (url: string) => (await fetch(url)).json(),
  post: async (url: string, data: any) => (await fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data) })).json(),
};
EOF

cat > apps/web/src/App.tsx << 'EOF'
import { useState } from 'react';
import { LayoutDashboard, ClipboardList, Package, BookOpen, User, Plus, Search, ChevronRight, CheckCircle2, Play, AlertTriangle, Settings, Users } from 'lucide-react';

const MOCK_ORDERS = [
  { id: '1', number: 'ORD-0001', product: 'Каркас верстака', status: 'IN_PROGRESS', plan: 10, done: 4, defect: 0, price: 320 },
  { id: '2', number: 'ORD-0002', product: 'Стеллаж цеховой', status: 'DRAFT', plan: 5, done: 0, defect: 0, price: 210 },
  { id: '3', number: 'ORD-0003', product: 'Каркас верстака', status: 'DONE', plan: 8, done: 8, defect: 1, price: 320 },
];

const MOCK_INV = [
  { id: '1', sku: 'TR-40', name: 'Труба профильная 40x20', stock: 240, unit: 'м', price: 6.5, reserved: 80 },
  { id: '2', sku: 'ST-02', name: 'Лист стальной 2мм', stock: 80, unit: 'шт', price: 24.0, reserved: 10 },
  { id: '3', sku: 'KR-RAL', name: 'Краска порошковая', stock: 12, unit: 'кг', price: 18.0, reserved: 2 },
];

const MOCK_RECIPES = [
  { id: '1', name: 'Каркас верстака', price: 320, ops: ['Раскрой', 'Сварка'], mats: 2 },
  { id: '2', name: 'Стеллаж цеховой', price: 210, ops: ['Сборка', 'Покраска'], mats: 2 },
];

export default function App() {
  const [tab, setTab] = useState('dashboard');
  const [role, setRole] = useState('OWNER');

  return (
    <div className="min-h-screen pb-20">
      <header className="sticky top-0 z-10 bg-[#0e1420] border-b border-slate-800 p-4">
        <div className="max-w-2xl mx-auto flex justify-between items-center">
          <div>
            <h1 className="text-sm font-bold text-white">NexusFlow</h1>
            <p className="text-[11px] text-slate-500">Роль: {role}</p>
          </div>
          <select value={role} onChange={e => setRole(e.target.value)} className="text-xs bg-slate-800 border border-slate-700 rounded px-2 py-1">
            <option value="OWNER">Владелец</option>
            <option value="DIRECTOR">Директор</option>
            <option value="MASTER">Мастер</option>
            <option value="WORKER">Рабочий</option>
          </select>
        </div>
      </header>

      <main className="max-w-2xl mx-auto p-4 space-y-4">
        {tab === 'dashboard' && (
          <div className="space-y-4">
            <h2 className="text-lg font-bold text-white">Пульт директора</h2>
            <div className="grid grid-cols-2 gap-3">
              <div className="bg-slate-900 border border-slate-800 border-l-4 border-l-emerald-500 p-4 rounded-xl">
                <div className="text-[10px] text-slate-500 font-bold uppercase">Выручка</div>
                <div className="text-xl font-bold text-white mt-1">2560.00 <span className="text-xs text-slate-500">BYN</span></div>
              </div>
              <div className="bg-slate-900 border border-slate-800 border-l-4 border-l-amber-500 p-4 rounded-xl">
                <div className="text-[10px] text-slate-500 font-bold uppercase">Себестоимость</div>
                <div className="text-xl font-bold text-white mt-1">1240.00 <span className="text-xs text-slate-500">BYN</span></div>
              </div>
              <div className="bg-slate-900 border border-slate-800 border-l-4 border-l-blue-500 p-4 rounded-xl">
                <div className="text-[10px] text-slate-500 font-bold uppercase">Сделка</div>
                <div className="text-xl font-bold text-white mt-1">450.00 <span className="text-xs text-slate-500">BYN</span></div>
              </div>
              <div className="bg-slate-900 border border-slate-800 border-l-4 border-l-purple-500 p-4 rounded-xl">
                <div className="text-[10px] text-slate-500 font-bold uppercase">Маржа</div>
                <div className="text-xl font-bold text-emerald-400 mt-1">870.00 <span className="text-xs text-slate-500">BYN</span></div>
              </div>
            </div>
            <div className="bg-slate-900 border border-slate-800 p-4 rounded-xl">
              <div className="text-sm font-bold text-white mb-2">Выполнение плана</div>
              <div className="text-2xl font-bold text-white">60%</div>
              <div className="h-2 bg-slate-800 rounded-full mt-2"><div className="h-full bg-emerald-500 rounded-full" style={{ width: '60%' }}></div></div>
            </div>
          </div>
        )}

        {tab === 'orders' && (
          <div className="space-y-4">
            <div className="flex justify-between items-center">
              <h2 className="text-lg font-bold text-white">Заказы</h2>
              <button className="bg-blue-600 text-white p-2 rounded-lg"><Plus size={16} /></button>
            </div>
            {MOCK_ORDERS.map(o => (
              <div key={o.id} className="bg-slate-900 border border-slate-800 p-3 rounded-xl">
                <div className="flex justify-between items-start">
                  <div>
                    <div className="text-sm font-bold text-white">{o.number}</div>
                    <div className="text-xs text-slate-400">{o.product}</div>
                    <div className="text-[11px] text-slate-500 mt-1">План: {o.plan} · Годн: {o.done} · Брак: {o.defect}</div>
                  </div>
                  <span className="text-[10px] font-bold px-2 py-1 rounded bg-slate-800 text-slate-300">{o.status}</span>
                </div>
              </div>
            ))}
          </div>
        )}

        {tab === 'inventory' && (
          <div className="space-y-4">
            <div className="flex justify-between items-center">
              <h2 className="text-lg font-bold text-white">Склад</h2>
              <button className="bg-blue-600 text-white p-2 rounded-lg"><Plus size={16} /></button>
            </div>
            {MOCK_INV.map(i => (
              <div key={i.id} className="bg-slate-900 border border-slate-800 p-3 rounded-xl flex justify-between">
                <div>
                  <div className="text-sm font-bold text-white">{i.name}</div>
                  <div className="text-xs text-slate-500 font-mono mt-1">{i.sku} · {i.price} BYN</div>
                </div>
                <div className="text-right">
                  <div className="text-sm font-bold text-white">{i.stock} {i.unit}</div>
                  <div className="text-xs text-amber-400">Бронь: {i.reserved}</div>
                </div>
              </div>
            ))}
          </div>
        )}

        {tab === 'recipes' && (
          <div className="space-y-4">
            <div className="flex justify-between items-center">
              <h2 className="text-lg font-bold text-white">Рецепты</h2>
              <button className="bg-blue-600 text-white p-2 rounded-lg"><Plus size={16} /></button>
            </div>
            {MOCK_RECIPES.map(r => (
              <div key={r.id} className="bg-slate-900 border border-slate-800 p-3 rounded-xl">
                <div className="text-sm font-bold text-white">{r.name} · {r.price} BYN</div>
                <div className="text-xs text-slate-500 mt-1">Этапов: {r.ops.length} · Материалов: {r.mats}</div>
                <div className="flex gap-1 mt-2">
                  {r.ops.map(op => <span key={op} className="text-[10px] bg-slate-800 px-1.5 py-0.5 rounded text-slate-400">{op}</span>)}
                </div>
              </div>
            ))}
          </div>
        )}

        {tab === 'profile' && (
          <div className="space-y-4">
            <h2 className="text-lg font-bold text-white">Профиль</h2>
            <div className="bg-slate-900 border border-slate-800 p-4 rounded-xl">
              <div className="text-sm font-bold text-white">Иван Рабочий</div>
              <div className="text-xs text-slate-500">Роль: {role}</div>
            </div>
            <div className="bg-slate-900 border border-slate-800 p-4 rounded-xl">
              <div className="text-xs text-slate-500 font-bold uppercase mb-1">Моя сделка</div>
              <div className="text-2xl font-bold text-emerald-400">450.00 BYN</div>
              <div className="text-xs text-slate-500 mt-1">Сдано годных: 12 шт. · Брак: 1 шт.</div>
            </div>
          </div>
        )}
      </main>

      <nav className="fixed bottom-0 w-full bg-[#090d14] border-t border-slate-800 pb-safe">
        <div className="max-w-2xl mx-auto flex justify-around p-2">
          {[
            { id: 'dashboard', icon: LayoutDashboard, label: 'Пульт' },
            { id: 'orders', icon: ClipboardList, label: 'Заказы' },
            { id: 'inventory', icon: Package, label: 'Склад' },
            { id: 'recipes', icon: BookOpen, label: 'Рецепты' },
            { id: 'profile', icon: User, label: 'Профиль' },
          ].map(t => (
            <button key={t.id} onClick={() => setTab(t.id)} className={`flex flex-col items-center gap-1 p-2 ${tab === t.id ? 'text-blue-400' : 'text-slate-500'}`}>
              <t.icon size={20} />
              <span className="text-[10px] font-semibold">{t.label}</span>
            </button>
          ))}
        </div>
      </nav>
    </div>
  );
}
EOF
