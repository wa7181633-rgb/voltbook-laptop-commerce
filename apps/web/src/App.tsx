import React, { useMemo, useState } from 'react';
import {
  Cpu,
  GitCompare,
  Heart,
  Laptop as LaptopIcon,
  Moon,
  Search,
  ShieldCheck,
  ShoppingCart,
  Sliders,
  Sparkles,
  Sun,
  X,
} from 'lucide-react';
import { useStore, OrderStatus } from './store/useStore';
import { Laptop, Variant } from './data/catalog';
import { runAiRecommender } from './lib/recommender';

type Tab = 'store' | 'advisor' | 'orders' | 'admin';

export default function App() {
  const {
    darkMode,
    toggleTheme,
    catalog,
    cart,
    wishlist,
    compareIds,
    promoCode,
    orders,
    addToCart,
    updateQty,
    removeFromCart,
    toggleWishlist,
    toggleCompare,
    applyPromo,
    placeOrder,
    updateStock,
    updateOrderStatus,
  } = useStore();

  const [tab, setTab] = useState<Tab>('store');
  const [query, setQuery] = useState('');
  const [category, setCategory] = useState<string>('all');
  const [minRam, setMinRam] = useState<number>(0);
  const [maxPrice, setMaxPrice] = useState<number>(4000);
  const [configLaptop, setConfigLaptop] = useState<Laptop | null>(null);
  const [selectedVariant, setSelectedVariant] = useState<Variant | null>(null);
  const [showCompare, setShowCompare] = useState(false);
  const [showCart, setShowCart] = useState(false);
  const [promoInput, setPromoInput] = useState('');
  const [promoMsg, setPromoMsg] = useState('');

  // AI Advisor weights
  const [budgetMax, setBudgetMax] = useState(2500);
  const [gaming, setGaming] = useState(7);
  const [portability, setPortability] = useState(6);
  const [battery, setBattery] = useState(6);
  const [creator, setCreator] = useState(7);

  const filteredCatalog = useMemo(() => {
    return catalog.filter((l) => {
      if (category !== 'all' && l.category !== category) return false;
      if (
        query &&
        !`${l.brand} ${l.model} ${l.tagline} ${l.variants.map((v) => `${v.cpu} ${v.gpu}`).join(' ')}`
          .toLowerCase()
          .includes(query.toLowerCase())
      ) {
        return false;
      }
      return l.variants.some((v) => v.ramGb >= minRam && v.price <= maxPrice);
    });
  }, [catalog, category, query, minRam, maxPrice]);

  const aiMatches = useMemo(
    () => runAiRecommender(catalog, { budgetMax, gaming, portability, battery, creator }),
    [catalog, budgetMax, gaming, portability, battery, creator],
  );

  const comparedLaptops = catalog.filter((l) => compareIds.includes(l.id));
  const cartCount = cart.reduce((s, i) => s + i.qty, 0);
  const subtotal = cart.reduce((s, i) => s + i.variant.price * i.qty, 0);
  const discount =
    promoCode === 'VOLT10'
      ? Math.round(subtotal * 0.1)
      : promoCode === 'PRO200' && subtotal >= 1500
        ? 200
        : 0;

  return (
    <div className="min-h-screen transition-colors">
      {/* Top Navbar */}
      <header className="sticky top-0 z-30 border-b border-slate-200 dark:border-slate-800 bg-white/85 dark:bg-[#090D16]/85 backdrop-blur">
        <div className="max-w-7xl mx-auto px-4 h-16 flex items-center justify-between gap-4">
          <div className="flex items-center gap-2 font-bold text-lg tracking-tight">
            <div className="p-1.5 rounded-lg bg-indigo-600 text-white">
              <LaptopIcon className="w-5 h-5" />
            </div>
            <span>VoltBook</span>
            <span className="hidden sm:inline text-xs font-medium px-2 py-0.5 rounded-full bg-indigo-500/15 text-indigo-400">
              Gemini × DeepSeek
            </span>
          </div>

          <nav className="flex items-center gap-1 text-sm font-medium">
            {([
              ['store', 'Storefront'],
              ['advisor', 'AI Advisor'],
              ['orders', `Orders (${orders.length})`],
              ['admin', 'Admin'],
            ] as const).map(([id, label]) => (
              <button
                key={id}
                onClick={() => setTab(id)}
                className={`px-3 py-1.5 rounded-lg transition ${
                  tab === id
                    ? 'bg-indigo-600 text-white'
                    : 'text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800'
                }`}
              >
                {label}
              </button>
            ))}
          </nav>

          <div className="flex items-center gap-2">
            <button
              onClick={() => setShowCompare(true)}
              className="relative px-3 py-1.5 rounded-lg border border-slate-200 dark:border-slate-700 text-sm flex items-center gap-1.5 hover:border-indigo-500"
            >
              <GitCompare className="w-4 h-4" />
              <span className="hidden md:inline">Compare</span>
              <span className="px-1.5 py-0.5 text-xs rounded-full bg-indigo-600 text-white">
                {compareIds.length}
              </span>
            </button>
            <button
              onClick={() => setShowCart(true)}
              className="relative px-3 py-1.5 rounded-lg bg-indigo-600 hover:bg-indigo-500 text-white text-sm flex items-center gap-1.5"
            >
              <ShoppingCart className="w-4 h-4" />
              <span>{cartCount}</span>
            </button>
            <button
              onClick={toggleTheme}
              aria-label="Toggle theme"
              className="p-2 rounded-lg border border-slate-200 dark:border-slate-700"
            >
              {darkMode ? <Sun className="w-4 h-4" /> : <Moon className="w-4 h-4" />}
            </button>
          </div>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 py-8">
        {tab === 'store' && (
          <>
            {/* Hero + Smart Hardware Filters */}
            <section className="mb-8 rounded-2xl p-6 bg-gradient-to-r from-indigo-600/15 via-slate-900/10 to-emerald-500/10 border border-slate-200 dark:border-slate-800">
              <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 mb-5">
                <div>
                  <h1 className="text-2xl md:text-3xl font-bold">
                    Flagship Laptops, Engineered to Spec
                  </h1>
                  <p className="text-sm text-slate-600 dark:text-slate-400 mt-1">
                    Filter by silicon, compare up to 4 machines side-by-side, or let the AI Advisor score your exact workload.
                  </p>
                </div>
                <button
                  onClick={() => setTab('advisor')}
                  className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-indigo-600 hover:bg-indigo-500 text-white text-sm font-semibold shrink-0"
                >
                  <Sparkles className="w-4 h-4" /> Launch AI Laptop Advisor
                </button>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-4 gap-3">
                <div className="relative">
                  <Search className="w-4 h-4 absolute left-3 top-3 text-slate-400" />
                  <input
                    value={query}
                    onChange={(e) => setQuery(e.target.value)}
                    placeholder="Search RTX 5080, M4 Pro, OLED..."
                    className="w-full pl-9 pr-3 py-2 rounded-xl bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700 text-sm"
                  />
                </div>
                <select
                  value={category}
                  onChange={(e) => setCategory(e.target.value)}
                  className="px-3 py-2 rounded-xl bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700 text-sm"
                >
                  <option value="all">All Categories</option>
                  <option value="gaming">Gaming</option>
                  <option value="creator">Creator</option>
                  <option value="ultrabook">Ultrabook</option>
                </select>
                <select
                  value={minRam}
                  onChange={(e) => setMinRam(Number(e.target.value))}
                  className="px-3 py-2 rounded-xl bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700 text-sm"
                >
                  <option value={0}>Any RAM</option>
                  <option value={16}>16GB+ RAM</option>
                  <option value={32}>32GB+ RAM</option>
                  <option value={48}>48GB+ RAM</option>
                </select>
                <div className="flex items-center gap-2 px-3 py-2 rounded-xl bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700 text-xs">
                  <Sliders className="w-4 h-4 text-indigo-400" />
                  <span>Max ${maxPrice}</span>
                  <input
                    type="range"
                    min={1000}
                    max={4000}
                    step={100}
                    value={maxPrice}
                    onChange={(e) => setMaxPrice(Number(e.target.value))}
                    className="w-full accent-indigo-500"
                  />
                </div>
              </div>
            </section>

            {/* Product Grid */}
            <section className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
              {filteredCatalog.map((laptop) => {
                const base = laptop.variants[0];
                const isCompared = compareIds.includes(laptop.id);
                const isWished = wishlist.includes(laptop.id);
                return (
                  <article
                    key={laptop.id}
                    className="rounded-2xl overflow-hidden border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900/70 flex flex-col"
                  >
                    <div className="relative h-48 overflow-hidden bg-slate-800">
                      <img
                        src={laptop.image}
                        alt={laptop.model}
                        className="w-full h-full object-cover"
                      />
                      <span className="absolute top-3 left-3 px-2.5 py-1 rounded-full text-xs font-semibold uppercase bg-black/70 text-white">
                        {laptop.category}
                      </span>
                      <button
                        onClick={() => toggleWishlist(laptop.id)}
                        className={`absolute top-3 right-3 p-2 rounded-full bg-black/60 ${
                          isWished ? 'text-rose-500' : 'text-white'
                        }`}
                      >
                        <Heart className="w-4 h-4" fill={isWished ? 'currentColor' : 'none'} />
                      </button>
                    </div>
                    <div className="p-5 flex-1 flex flex-col">
                      <div className="text-xs font-semibold text-indigo-500 uppercase">
                        {laptop.brand}
                      </div>
                      <h2 className="text-lg font-bold mt-0.5">{laptop.model}</h2>
                      <p className="text-xs text-slate-500 dark:text-slate-400 mt-1">
                        {laptop.tagline}
                      </p>

                      <div className="flex flex-wrap gap-1.5 mt-3 text-xs">
                        <span className="px-2 py-1 rounded-md bg-slate-100 dark:bg-slate-800">
                          {base.cpu}
                        </span>
                        <span className="px-2 py-1 rounded-md bg-slate-100 dark:bg-slate-800">
                          {base.gpu}
                        </span>
                        <span className="px-2 py-1 rounded-md bg-slate-100 dark:bg-slate-800">
                          {base.displayIn}" {base.displayHz}Hz {base.panelType}
                        </span>
                      </div>

                      <div className="mt-auto pt-4 flex items-center justify-between border-t border-slate-100 dark:border-slate-800">
                        <div>
                          <div className="text-xs text-slate-400">Starting at</div>
                          <div className="text-xl font-bold">${base.price.toLocaleString()}</div>
                        </div>
                        <div className="flex items-center gap-2">
                          <button
                            onClick={() => toggleCompare(laptop.id)}
                            className={`px-2.5 py-2 rounded-xl text-xs font-semibold border ${
                              isCompared
                                ? 'border-emerald-500 text-emerald-500 bg-emerald-500/10'
                                : 'border-slate-300 dark:border-slate-700'
                            }`}
                          >
                            {isCompared ? 'Compared' : '+ Compare'}
                          </button>
                          <button
                            onClick={() => {
                              setConfigLaptop(laptop);
                              setSelectedVariant(laptop.variants[0]);
                            }}
                            className="px-3.5 py-2 rounded-xl bg-indigo-600 hover:bg-indigo-500 text-white text-xs font-semibold"
                          >
                            Configure
                          </button>
                        </div>
                      </div>
                    </div>
                  </article>
                );
              })}
            </section>
          </>
        )}

        {tab === 'advisor' && (
          <section className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            <div className="p-6 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-5">
              <div className="flex items-center gap-2 font-bold text-lg">
                <Sparkles className="w-5 h-5 text-indigo-500" /> AI Laptop Recommender
              </div>
              <p className="text-xs text-slate-500 dark:text-slate-400">
                Powered by the deterministic Gemini × DeepSeek weighted hardware scoring engine.
              </p>

              {[
                { label: `Max Budget ($${budgetMax})`, val: budgetMax, min: 1000, max: 4000, step: 100, set: setBudgetMax },
                { label: `Gaming Priority (${gaming}/10)`, val: gaming, min: 0, max: 10, step: 1, set: setGaming },
                { label: `Portability (${portability}/10)`, val: portability, min: 0, max: 10, step: 1, set: setPortability },
                { label: `Battery Endurance (${battery}/10)`, val: battery, min: 0, max: 10, step: 1, set: setBattery },
                { label: `Creator / Dev Power (${creator}/10)`, val: creator, min: 0, max: 10, step: 1, set: setCreator },
              ].map((s) => (
                <div key={s.label}>
                  <div className="flex justify-between text-xs font-medium mb-1">
                    <span>{s.label}</span>
                  </div>
                  <input
                    type="range"
                    min={s.min}
                    max={s.max}
                    step={s.step}
                    value={s.val}
                    onChange={(e) => s.set(Number(e.target.value))}
                    className="w-full accent-indigo-500"
                  />
                </div>
              ))}
            </div>

            <div className="lg:col-span-2 space-y-4">
              {aiMatches.map((m, idx) => (
                <div
                  key={m.variant.id}
                  className="p-5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex flex-col sm:flex-row gap-4 justify-between"
                >
                  <div>
                    <div className="flex items-center gap-2">
                      <span className="px-2 py-0.5 rounded-full text-xs font-bold bg-emerald-500/15 text-emerald-400">
                        #{idx + 1} · {m.score}% Match
                      </span>
                      <span className="text-xs text-slate-400">{m.variant.sku}</span>
                    </div>
                    <h3 className="text-lg font-bold mt-1">
                      {m.laptop.brand} {m.laptop.model} ({m.variant.ramGb}GB / {m.variant.storageGb / 1024}TB)
                    </h3>
                    <ul className="mt-2 space-y-1 text-xs text-slate-500 dark:text-slate-300">
                      {m.reasons.map((r) => (
                        <li key={r}>• {r}</li>
                      ))}
                    </ul>
                  </div>
                  <div className="flex flex-col justify-between items-end shrink-0">
                    <div className="text-xl font-bold">${m.variant.price.toLocaleString()}</div>
                    <button
                      onClick={() => {
                        addToCart(m.laptop, m.variant);
                        setShowCart(true);
                      }}
                      className="px-4 py-2 rounded-xl bg-indigo-600 hover:bg-indigo-500 text-white text-xs font-semibold"
                    >
                      Add to Cart
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </section>
        )}

        {tab === 'orders' && (
          <section className="space-y-4">
            <h2 className="text-xl font-bold">Order Tracking Timeline</h2>
            {orders.length === 0 ? (
              <p className="text-sm text-slate-500">No orders placed yet. Add a laptop to cart to test instant checkout.</p>
            ) : (
              orders.map((order) => {
                const steps: OrderStatus[] = ['PLACED', 'PAID', 'PACKED', 'SHIPPED', 'DELIVERED'];
                const activeIdx = steps.indexOf(order.status);
                return (
                  <div
                    key={order.id}
                    className="p-5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900"
                  >
                    <div className="flex justify-between items-center mb-4">
                      <div>
                        <span className="font-bold">{order.id}</span>
                        <span className="text-xs text-slate-400 ml-2">{order.createdAt}</span>
                      </div>
                      <span className="font-bold text-indigo-400">${order.total.toLocaleString()}</span>
                    </div>
                    <div className="grid grid-cols-5 gap-2 text-center text-xs">
                      {steps.map((st, idx) => (
                        <div
                          key={st}
                          className={`py-2 rounded-lg font-semibold ${
                            idx <= activeIdx
                              ? 'bg-emerald-500/20 text-emerald-400 border border-emerald-500/40'
                              : 'bg-slate-100 dark:bg-slate-800 text-slate-400'
                          }`}
                        >
                          {st}
                        </div>
                      ))}
                    </div>
                  </div>
                );
              })
            )}
          </section>
        )}

        {tab === 'admin' && (
          <section className="space-y-6">
            <div className="flex items-center gap-2">
              <ShieldCheck className="w-6 h-6 text-indigo-500" />
              <h2 className="text-xl font-bold">Admin Inventory & Order Control</h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
                <div className="text-xs text-slate-400">Total Revenue</div>
                <div className="text-2xl font-bold mt-1">
                  ${orders.reduce((s, o) => s + o.total, 0).toLocaleString()}
                </div>
              </div>
              <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
                <div className="text-xs text-slate-400">Active Orders</div>
                <div className="text-2xl font-bold mt-1">{orders.length}</div>
              </div>
              <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
                <div className="text-xs text-slate-400">Low Stock SKUs (≤5)</div>
                <div className="text-2xl font-bold mt-1 text-amber-400">
                  {catalog.flatMap((l) => l.variants).filter((v) => v.stock <= 5).length}
                </div>
              </div>
            </div>

            <div className="rounded-2xl border border-slate-200 dark:border-slate-800 overflow-x-auto bg-white dark:bg-slate-900">
              <table className="w-full text-sm text-left">
                <thead className="bg-slate-100 dark:bg-slate-800 text-xs uppercase">
                  <tr>
                    <th className="p-3">SKU</th>
                    <th className="p-3">Model</th>
                    <th className="p-3">Price</th>
                    <th className="p-3">Stock</th>
                  </tr>
                </thead>
                <tbody>
                  {catalog.flatMap((l) =>
                    l.variants.map((v) => (
                      <tr key={v.id} className="border-t border-slate-200 dark:border-slate-800">
                        <td className="p-3 font-mono text-xs">{v.sku}</td>
                        <td className="p-3">
                          {l.brand} {l.model} ({v.ramGb}GB)
                        </td>
                        <td className="p-3">${v.price.toLocaleString()}</td>
                        <td className="p-3 flex items-center gap-2">
                          <button
                            onClick={() => updateStock(l.id, v.id, v.stock - 1)}
                            className="px-2 py-0.5 rounded bg-slate-200 dark:bg-slate-800"
                          >
                            -
                          </button>
                          <span className={v.stock <= 5 ? 'text-amber-400 font-bold' : ''}>
                            {v.stock}
                          </span>
                          <button
                            onClick={() => updateStock(l.id, v.id, v.stock + 1)}
                            className="px-2 py-0.5 rounded bg-slate-200 dark:bg-slate-800"
                          >
                            +
                          </button>
                        </td>
                      </tr>
                    )),
                  )}
                </tbody>
              </table>
            </div>

            {orders.length > 0 && (
              <div className="space-y-2">
                <h3 className="font-bold">Update Order Status</h3>
                {orders.map((o) => (
                  <div
                    key={o.id}
                    className="p-3 rounded-xl border border-slate-200 dark:border-slate-800 flex items-center justify-between"
                  >
                    <span className="font-mono text-sm">{o.id}</span>
                    <select
                      value={o.status}
                      onChange={(e) => updateOrderStatus(o.id, e.target.value as OrderStatus)}
                      className="px-3 py-1 rounded-lg bg-slate-100 dark:bg-slate-800 text-sm"
                    >
                      {(['PLACED', 'PAID', 'PACKED', 'SHIPPED', 'DELIVERED'] as OrderStatus[]).map(
                        (st) => (
                          <option key={st} value={st}>
                            {st}
                          </option>
                        ),
                      )}
                    </select>
                  </div>
                ))}
              </div>
            )}
          </section>
        )}
      </main>

      {/* Interactive Laptop Configurator Modal */}
      {configLaptop && selectedVariant && (
        <div className="fixed inset-0 z-50 bg-black/70 flex items-center justify-center p-4">
          <div className="w-full max-w-lg rounded-2xl bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700 p-6">
            <div className="flex justify-between items-start mb-4">
              <div>
                <h3 className="text-xl font-bold">
                  {configLaptop.brand} {configLaptop.model}
                </h3>
                <p className="text-xs text-slate-400">Select Hardware Configuration</p>
              </div>
              <button onClick={() => setConfigLaptop(null)}>
                <X className="w-5 h-5" />
              </button>
            </div>
            <div className="space-y-3">
              {configLaptop.variants.map((v) => (
                <button
                  key={v.id}
                  onClick={() => setSelectedVariant(v)}
                  className={`w-full text-left p-4 rounded-xl border transition ${
                    selectedVariant.id === v.id
                      ? 'border-indigo-500 bg-indigo-500/10'
                      : 'border-slate-200 dark:border-slate-700'
                  }`}
                >
                  <div className="flex justify-between font-bold">
                    <span>
                      {v.ramGb}GB RAM · {v.storageGb >= 1024 ? `${v.storageGb / 1024}TB` : `${v.storageGb}GB`} SSD
                    </span>
                    <span>${v.price.toLocaleString()}</span>
                  </div>
                  <div className="text-xs text-slate-400 mt-1 flex items-center gap-1">
                    <Cpu className="w-3.5 h-3.5" /> {v.cpu} · {v.gpu} · {v.color}
                  </div>
                </button>
              ))}
            </div>
            <button
              onClick={() => {
                addToCart(configLaptop, selectedVariant);
                setConfigLaptop(null);
                setShowCart(true);
              }}
              className="mt-5 w-full py-3 rounded-xl bg-indigo-600 hover:bg-indigo-500 text-white font-semibold"
            >
              Add to Cart — ${selectedVariant.price.toLocaleString()}
            </button>
          </div>
        </div>
      )}

      {/* Side-by-Side Spec Comparator Modal */}
      {showCompare && (
        <div className="fixed inset-0 z-50 bg-black/70 flex items-center justify-center p-4">
          <div className="w-full max-w-4xl max-h-[85vh] overflow-auto rounded-2xl bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-700 p-6">
            <div className="flex justify-between items-center mb-4">
              <h3 className="text-lg font-bold">Side-by-Side Spec Comparator ({comparedLaptops.length}/4)</h3>
              <button onClick={() => setShowCompare(false)}>
                <X className="w-5 h-5" />
              </button>
            </div>
            {comparedLaptops.length === 0 ? (
              <p className="text-sm text-slate-400">Select laptops with "+ Compare" to view specs.</p>
            ) : (
              <table className="w-full text-sm">
                <thead>
                  <tr>
                    <th className="p-2 text-left text-slate-400">Spec</th>
                    {comparedLaptops.map((l) => (
                      <th key={l.id} className="p-2 text-left font-bold">
                        {l.brand} {l.model}
                      </th>
                    ))}
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-200 dark:divide-slate-800">
                  {[
                    ['Price', (v: Variant) => `$${v.price.toLocaleString()}`],
                    ['CPU', (v: Variant) => `${v.cpu} (${v.cpuCores}c)`],
                    ['GPU', (v: Variant) => v.gpu],
                    ['RAM / SSD', (v: Variant) => `${v.ramGb}GB / ${v.storageGb}GB`],
                    ['Display', (v: Variant) => `${v.displayIn}" ${v.displayHz}Hz ${v.panelType}`],
                    ['Weight', (v: Variant) => `${v.weightKg} kg`],
                    ['Battery', (v: Variant) => `${v.batteryWh} Wh`],
                  ].map(([label, fn]) => (
                    <tr key={label as string}>
                      <td className="p-2 font-semibold text-slate-400">{label as string}</td>
                      {comparedLaptops.map((l) => (
                        <td key={l.id} className="p-2">
                          {(fn as (v: Variant) => string)(l.variants[0])}
                        </td>
                      ))}
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>
        </div>
      )}

      {/* Persistent Cart Drawer */}
      {showCart && (
        <div className="fixed inset-0 z-50 bg-black/60 flex justify-end">
          <div className="w-full max-w-md bg-white dark:bg-slate-900 h-full p-6 flex flex-col border-l border-slate-200 dark:border-slate-800">
            <div className="flex justify-between items-center mb-4">
              <h3 className="text-lg font-bold">Your Cart ({cartCount})</h3>
              <button onClick={() => setShowCart(false)}>
                <X className="w-5 h-5" />
              </button>
            </div>
            <div className="flex-1 overflow-auto space-y-3">
              {cart.length === 0 ? (
                <p className="text-sm text-slate-400">Your cart is empty.</p>
              ) : (
                cart.map((item) => (
                  <div
                    key={item.variant.id}
                    className="p-3 rounded-xl border border-slate-200 dark:border-slate-800 flex justify-between gap-3"
                  >
                    <div>
                      <div className="font-semibold text-sm">{item.laptopName}</div>
                      <div className="text-xs text-slate-400">
                        {item.variant.ramGb}GB / {item.variant.gpu}
                      </div>
                      <div className="mt-2 flex items-center gap-2 text-xs">
                        <button
                          onClick={() => updateQty(item.variant.id, -1)}
                          className="px-2 py-0.5 rounded bg-slate-200 dark:bg-slate-800"
                        >
                          -
                        </button>
                        <span>{item.qty}</span>
                        <button
                          onClick={() => updateQty(item.variant.id, 1)}
                          className="px-2 py-0.5 rounded bg-slate-200 dark:bg-slate-800"
                        >
                          +
                        </button>
                        <button
                          onClick={() => removeFromCart(item.variant.id)}
                          className="text-rose-400 ml-2"
                        >
                          Remove
                        </button>
                      </div>
                    </div>
                    <div className="font-bold text-sm">
                      ${(item.variant.price * item.qty).toLocaleString()}
                    </div>
                  </div>
                ))
              )}
            </div>

            <div className="pt-4 border-t border-slate-200 dark:border-slate-800 space-y-3">
              <div className="flex gap-2">
                <input
                  value={promoInput}
                  onChange={(e) => setPromoInput(e.target.value)}
                  placeholder="Promo (VOLT10 or PRO200)"
                  className="flex-1 px-3 py-2 rounded-xl bg-slate-100 dark:bg-slate-800 text-xs"
                />
                <button
                  onClick={() => setPromoMsg(applyPromo(promoInput).message)}
                  className="px-3 py-2 rounded-xl bg-slate-800 dark:bg-slate-700 text-white text-xs font-semibold"
                >
                  Apply
                </button>
              </div>
              {promoMsg && <div className="text-xs text-emerald-400">{promoMsg}</div>}
              <div className="flex justify-between text-sm">
                <span>Subtotal</span>
                <span>${subtotal.toLocaleString()}</span>
              </div>
              {discount > 0 && (
                <div className="flex justify-between text-sm text-emerald-400">
                  <span>Discount ({promoCode})</span>
                  <span>-${discount.toLocaleString()}</span>
                </div>
              )}
              <div className="flex justify-between font-bold text-lg">
                <span>Total</span>
                <span>${Math.max(0, subtotal - discount).toLocaleString()}</span>
              </div>
              <button
                disabled={cart.length === 0}
                onClick={() => {
                  placeOrder();
                  setShowCart(false);
                  setTab('orders');
                }}
                className="w-full py-3 rounded-xl bg-indigo-600 disabled:opacity-40 hover:bg-indigo-500 text-white font-semibold"
              >
                Checkout & Track Order
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
