#!/bin/bash
mkdir -p apps/web/src/{components,screens,lib}

cat > apps/web/package.json << 'EOF'
{
  "name": "web", "private": true, "version": "0.0.0", "type": "module",
  "scripts": { "dev": "vite", "build": "tsc -b && vite build", "preview": "vite preview" },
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
EOF

cat > apps/web/src/App.tsx << 'EOF'
import { useState } from 'react';
import { LayoutDashboard, ClipboardList, Package, BookOpen, User, Plus } from 'lucide-react';

export default function App() {
  const [tab, setTab] = useState('dashboard');
  return (
    <div className="min-h-screen pb-20">
      <header className="sticky top-0 z-10 bg-[#0e1420] border-b border-slate-800 p-4">
        <div className="max-w-2xl mx-auto flex justify-between items-center">
          <div><h1 className="text-sm font-bold text-white">NexusFlow</h1><p className="text-[11px] text-slate-500">Производственная система</p></div>
          <div className="text-xs bg-emerald-500/10 text-emerald-400 px-2 py-1 rounded border border-emerald-500/20">PRO</div>
        </div>
      </header>
      <main className="max-w-2xl mx-auto p-4 space-y-4">
        {tab === 'dashboard' && (<div className="space-y-4"><h2 className="text-lg font-bold text-white">Пульт директора</h2><div className="grid grid-cols-2 gap-3"><div className="bg-slate-900 border border-slate-800 p-4 rounded-xl"><div className="text-[10px] text-slate-500 font-bold uppercase">Выручка</div><div className="text-xl font-bold text-white mt-1">0.00 BYN</div></div><div className="bg-slate-900 border border-slate-800 p-4 rounded-xl"><div className="text-[10px] text-slate-500 font-bold uppercase">Маржа</div><div className="text-xl font-bold text-white mt-1">0.00 BYN</div></div></div></div>)}
        {tab === 'orders' && (<div className="space-y-4"><div className="flex justify-between items-center"><h2 className="text-lg font-bold text-white">Заказы</h2><button className="bg-blue-600 text-white p-2 rounded-lg"><Plus size={16} /></button></div><div className="bg-slate-900 border border-slate-800 p-8 rounded-xl text-center text-slate-500 text-sm">Заказов пока нет</div></div>)}
        {tab === 'inventory' && <h2 className="text-lg font-bold text-white">Склад</h2>}
        {tab === 'recipes' && <h2 className="text-lg font-bold text-white">Рецепты</h2>}
        {tab === 'profile' && <h2 className="text-lg font-bold text-white">Профиль</h2>}
      </main>
      <nav className="fixed bottom-0 w-full bg-[#090d14] border-t border-slate-800 pb-safe"><div className="max-w-2xl mx-auto flex justify-around p-2">{[{ id: 'dashboard', icon: LayoutDashboard, label: 'Пульт' },{ id: 'orders', icon: ClipboardList, label: 'Заказы' },{ id: 'inventory', icon: Package, label: 'Склад' },{ id: 'recipes', icon: BookOpen, label: 'Рецепты' },{ id: 'profile', icon: User, label: 'Профиль' },].map(t => (<button key={t.id} onClick={() => setTab(t.id)} className={`flex flex-col items-center gap-1 p-2 ${tab === t.id ? 'text-blue-400' : 'text-slate-500'}`}><t.icon size={20} /><span className="text-[10px] font-semibold">{t.label}</span></button>))}</div></nav>
    </div>
  );
}
EOF
