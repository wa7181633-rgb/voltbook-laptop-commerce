import React, { useMemo, useState } from 'react';
import {
  CheckCircle2,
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
  Star,
  Sun,
  X,
} from 'lucide-react';
import { useStore, OrderStatus } from './store/useStore';
import { Laptop, Variant } from './data/catalog';
import { runAiRecommender } from './lib/recommender';
import { FBR_COD_CAP_PKR, formatMoney, PaymentMethod, STRINGS, usdToPkr } from './lib/i18n';

type Tab = 'store' | 'advisor' | 'orders' | 'admin';

const PK_GATEWAYS: Array<{ id: PaymentMethod; label: string; badge: string; accent: string }> = [
  { id: 'jazzcash', label: 'JazzCash', badge: 'Wallet / MPIN', accent: 'border-red-500/60 bg-red-500/10' },
  { id: 'easypaisa', label: 'EasyPaisa', badge: 'Account / OTC', accent: 'border-emerald-500/60 bg-emerald-500/10' },
  { id: 'raast', label: 'Raast / Bank IBAN', badge: '0% Fee', accent: 'border-teal-500/60 bg-teal-500/10' },
  { id: 'cod', label: 'Cash on Delivery', badge: 'FBR Cap 200k', accent: 'border-amber-500/60 bg-amber-500/10' },
  { id: 'stripe', label: 'Visa / Mastercard', badge: 'Stripe', accent: 'border-indigo-500/60 bg-indigo-500/10' },
];

export default function App() {
  const {
    darkMode,
    currency,
    lang,
    paymentMethod,
    toggleTheme,
    toggleCurrency,
    toggleLang,
    setPaymentMethod,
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

  const t = STRINGS[lang];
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
  const [toast, setToast] = useState<string | null>(null);

  const [budgetMax, setBudgetMax] = useState(2500);
  const [gaming, setGaming] = useState(7);
  const [portability, setPortability] = useState(6);
  const [battery, setBattery] = useState(6);
  const [creator, setCreator] = useState(7);

  const notify = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 2600);
  };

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
  const bestRam = comparedLaptops.reduce((m, l) => Math.max(m, l.variants[0].ramGb), 0);
  const bestHz = comparedLaptops.reduce((m, l) => Math.max(m, l.variants[0].displayHz), 0);
  const lightestKg = comparedLaptops.reduce((m, l) => Math.min(m, l.variants[0].weightKg), 99);

  const cartCount = cart.reduce((s, i) => s + i.qty, 0);
  const subtotal = cart.reduce((s, i) => s + i.variant.price * i.qty, 0);
  const discount =
    promoCode === 'VOLT10'
      ? Math.round(subtotal * 0.1)
      : promoCode === 'PRO200' && subtotal >= 1500
        ? 200
        : 0;
  const finalTotalUsd = Math.max(0, subtotal - discount);
  const finalTotalPkr = usdToPkr(finalTotalUsd);
  const codAdvancePkr =
    paymentMethod === 'cod' && finalTotalPkr > FBR_COD_CAP_PKR
      ? Math.max(Math.ceil(finalTotalPkr * 0.1), finalTotalPkr - FBR_COD_CAP_PKR)
      : 0;

  return (
    <div className="min-h-screen transition-colors" dir={lang === 'ur' ? 'rtl' : 'ltr'}>
      {/* Floating Toast */}
      {toast && (
        <div className="fixed bottom-6 right-6 z-50 animate-fade-up flex items-center gap-2 px-4 py-3 rounded-2xl bg-slate-900 text-white border border-indigo-500/40 shadow-2xl text-sm font-semibold">
          <CheckCircle2 className="w-4 h-4 text-emerald-400" />
          <span>{toast}</span>
        </div>
      )}

      {/* Glass Header */}
      <header className="sticky top-0 z-30 border-b border-slate-200/70 dark:border-slate-800/80 bg-white/80 dark:bg-[#070B14]/80 backdrop-blur-xl">
        <div className="max-w-7xl mx-auto px-4 h-16 flex items-center justify-between gap-2">
          <div className="flex items-center gap-2.5 font-black text-lg tracking-tight">
            <div className="p-2 rounded-xl bg-gradient-to-br from-indigo-500 via-blue-500 to-cyan-400 text-white shadow-lg shadow-indigo-500/25">
              <LaptopIcon className="w-5 h-5" />
            </div>
            <span>VoltBook</span>
            <span className="hidden lg:inline text-[11px] font-bold px-2.5 py-0.5 rounded-full bg-emerald-500/15 text-emerald-400 border border-emerald-500/30">
              PK Flagship
            </span>
          </div>

          <nav className="flex items-center gap-1 text-xs sm:text-sm font-semibold">
            {([
              ['store', t.storefront],
              ['advisor', t.advisor],
              ['orders', `${t.orders} (${orders.length})`],
              ['admin', t.admin],
            ] as const).map(([id, label]) => (
              <button
                key={id}
                onClick={() => setTab(id)}
                className={`px-3 py-1.5 rounded-xl transition ${
                  tab === id
                    ? 'bg-gradient-to-r from-indigo-600 to-cyan-500 text-white shadow-md shadow-indigo-500/20'
                    : 'text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800/70'
                }`}
              >
                {label}
              </button>
            ))}
          </nav>

          <div className="flex items-center gap-1.5">
            <button onClick={toggleCurrency} className="px-2.5 py-1.5 rounded-xl border border-slate-200 dark:border-slate-700 text-xs font-extrabold hover:border-indigo-500">
              {currency}
            </button>
            <button onClick={toggleLang} className="px-2.5 py-1.5 rounded-xl border border-slate-200 dark:border-slate-700 text-xs font-extrabold hover:border-indigo-500">
              {lang === 'en' ? 'اردو' : 'EN'}
            </button>
            <button onClick={() => setShowCompare(true)} className="px-2.5 py-1.5 rounded-xl border border-slate-200 dark:border-slate-700 text-xs flex items-center gap-1 hover:border-indigo-500">
              <GitCompare className="w-4 h-4" />
              <span className="font-bold">{compareIds.length}</span>
            </button>
            <button onClick={() => setShowCart(true)} className="px-3.5 py-1.5 rounded-xl bg-gradient-to-r from-indigo-600 to-blue-500 hover:opacity-95 text-white text-xs font-bold flex items-center gap-1.5 shadow-lg shadow-indigo-500/25">
              <ShoppingCart className="w-4 h-4" />
              <span>{cartCount}</span>
            </button>
            <button onClick={toggleTheme} aria-label="Toggle theme" className="p-2 rounded-xl border border-slate-200 dark:border-slate-700">
              {darkMode ? <Sun className="w-4 h-4" /> : <Moon className="w-4 h-4" />}
            </button>
          </div>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 py-8">
        {tab === 'store' && (
          <>
            {/* Animated Mesh Hero */}
            <section className="mesh-hero animate-fade-up mb-8 rounded-3xl p-6 md:p-8 border border-slate-200/80 dark:border-slate-800/80 overflow-hidden">
              <div className="grid grid-cols-1 lg:grid-cols-5 gap-6 items-center mb-6">
                <div className="lg:col-span-3 space-y-3">
                  <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold bg-indigo-500/15 text-indigo-400 border border-indigo-500/30">
                    <Sparkles className="w-3.5 h-3.5" /> 2026 Flagship Silicon · RTX 50 Series & Apple M4
                  </span>
                  <h1 className="text-3xl md:text-4xl font-black tracking-tight leading-tight">
                    {t.heroTitle}
                  </h1>
                  <p className="text-sm text-slate-600 dark:text-slate-300 max-w-2xl">
                    {t.heroSub}
                  </p>
                  <div className="flex flex-wrap gap-3 pt-1">
                    <button
                      onClick={() => setTab('advisor')}
                      className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-gradient-to-r from-indigo-600 via-blue-600 to-cyan-500 text-white text-sm font-bold shadow-lg shadow-indigo-500/30 hover:scale-[1.02] transition"
                    >
                      <Sparkles className="w-4 h-4" /> {t.launchAdvisor}
                    </button>
                    <button
                      onClick={() => setShowCompare(true)}
                      className="px-4 py-2.5 rounded-xl border border-slate-300 dark:border-slate-700 text-sm font-bold hover:border-indigo-500 transition"
                    >
                      Compare ({compareIds.length}/4)
                    </button>
                  </div>
                </div>
                <div className="lg:col-span-2 hidden lg:block">
                  <div className="animate-float rounded-2xl overflow-hidden border border-indigo-500/30 shadow-2xl shadow-indigo-500/20">
                    <img
                      src={catalog[0].image}
                      alt={catalog[0].model}
                      className="w-full h-48 object-cover"
                    />
                    <div className="p-3 bg-slate-950/90 flex justify-between items-center text-white text-xs">
                      <span className="font-bold">{catalog[0].brand} {catalog[0].model}</span>
                      <span className="font-black text-cyan-400">{formatMoney(catalog[0].variants[0].price, currency)}</span>
                    </div>
                  </div>
                </div>
              </div>

              {/* Filter Bar */}
              <div className="grid grid-cols-1 md:grid-cols-4 gap-3">
                <div className="relative">
                  <Search className="w-4 h-4 absolute left-3 top-3 text-slate-400" />
                  <input
                    value={query}
                    onChange={(e) => setQuery(e.target.value)}
                    placeholder="RTX 5080, M4 Pro, OLED..."
                    className="w-full pl-9 pr-3 py-2.5 rounded-xl bg-white/90 dark:bg-slate-900/90 border border-slate-200 dark:border-slate-700 text-sm"
                  />
                </div>
                <select value={category} onChange={(e) => setCategory(e.target.value)} className="px-3 py-2.5 rounded-xl bg-white/90 dark:bg-slate-900/90 border border-slate-200 dark:border-slate-700 text-sm">
                  <option value="all">All Categories</option>
                  <option value="gaming">Gaming</option>
                  <option value="creator">Creator</option>
                  <option value="ultrabook">Ultrabook</option>
                </select>
                <select value={minRam} onChange={(e) => setMinRam(Number(e.target.value))} className="px-3 py-2.5 rounded-xl bg-white/90 dark:bg-slate-900/90 border border-slate-200 dark:border-slate-700 text-sm">
                  <option value={0}>Any RAM</option>
                  <option value={16}>16GB+ RAM</option>
                  <option value={32}>32GB+ RAM</option>
                  <option value={48}>48GB+ RAM</option>
                </select>
                <div className="flex items-center gap-2 px-3 py-2.5 rounded-xl bg-white/90 dark:bg-slate-900/90 border border-slate-200 dark:border-slate-700 text-xs font-semibold">
                  <Sliders className="w-4 h-4 text-indigo-400 shrink-0" />
                  <span className="whitespace-nowrap">{formatMoney(maxPrice, currency)}</span>
                  <input type="range" min={1000} max={4000} step={100} value={maxPrice} onChange={(e) => setMaxPrice(Number(e.target.value))} className="w-full accent-indigo-500" />
                </div>
              </div>
            </section>

            {/* Staggered Luxury Cards */}
            <section className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
              {filteredCatalog.map((laptop, idx) => {
                const base = laptop.variants[0];
                const isCompared = compareIds.includes(laptop.id);
                const isWished = wishlist.includes(laptop.id);
                return (
                  <article
                    key={laptop.id}
                    style={{ animationDelay: `${idx * 65}ms` }}
                    className="glass-card animate-fade-up rounded-2xl overflow-hidden border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#101727] flex flex-col group"
                  >
                    <div className="relative h-52 overflow-hidden bg-slate-900">
                      <img
                        src={laptop.image}
                        alt={laptop.model}
                        className="w-full h-full object-cover group-hover:scale-105 transition duration-500"
                      />
                      <span className="absolute top-3 left-3 px-2.5 py-1 rounded-full text-[11px] font-bold uppercase bg-black/75 text-white backdrop-blur flex items-center gap-1">
                        <Star className="w-3 h-3 text-amber-400 fill-amber-400" /> {laptop.rating} · {laptop.category}
                      </span>
                      <button
                        onClick={() => toggleWishlist(laptop.id)}
                        className={`absolute top-3 right-3 p-2 rounded-full bg-black/60 backdrop-blur transition hover:scale-110 ${
                          isWished ? 'text-rose-500' : 'text-white'
                        }`}
                      >
                        <Heart className="w-4 h-4" fill={isWished ? 'currentColor' : 'none'} />
                      </button>
                    </div>
                    <div className="p-5 flex-1 flex flex-col">
                      <div className="text-[11px] font-extrabold text-cyan-500 uppercase tracking-wider">{laptop.brand}</div>
                      <h2 className="text-lg font-extrabold mt-0.5">{laptop.model}</h2>
                      <p className="text-xs text-slate-500 dark:text-slate-400 mt-1">{laptop.tagline}</p>

                      <div className="flex flex-wrap gap-1.5 mt-3 text-[11px] font-semibold">
                        <span className="px-2 py-1 rounded-lg bg-indigo-500/10 text-indigo-400">{base.gpu}</span>
                        <span className="px-2 py-1 rounded-lg bg-slate-100 dark:bg-slate-800">{base.ramGb}GB RAM</span>
                        <span className="px-2 py-1 rounded-lg bg-slate-100 dark:bg-slate-800">{base.displayHz}Hz {base.panelType}</span>
                      </div>

                      <div className="mt-auto pt-4 flex items-center justify-between border-t border-slate-100 dark:border-slate-800/80">
                        <div>
                          <div className="text-[11px] text-slate-400">{t.startingAt}</div>
                          <div className="text-lg font-black">{formatMoney(base.price, currency)}</div>
                        </div>
                        <div className="flex items-center gap-2">
                          <button
                            onClick={() => toggleCompare(laptop.id)}
                            className={`px-2.5 py-2 rounded-xl text-xs font-bold border transition ${
                              isCompared
                                ? 'border-emerald-500 text-emerald-400 bg-emerald-500/10'
                                : 'border-slate-300 dark:border-slate-700 hover:border-indigo-500'
                            }`}
                          >
                            {isCompared ? '✓' : '+'} {t.compare}
                          </button>
                          <button
                            onClick={() => {
                              setConfigLaptop(laptop);
                              setSelectedVariant(laptop.variants[0]);
                            }}
                            className="px-3.5 py-2 rounded-xl bg-gradient-to-r from-indigo-600 to-blue-500 hover:opacity-95 text-white text-xs font-bold shadow-md shadow-indigo-500/20"
                          >
                            {t.configure}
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
          <section className="animate-fade-up grid grid-cols-1 lg:grid-cols-3 gap-6">
            <div className="p-6 rounded-3xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#101727] space-y-5">
              <div className="flex items-center gap-2 font-black text-lg">
                <Sparkles className="w-5 h-5 text-indigo-400" /> {t.advisor}
              </div>
              {[
                { label: `Max Budget (${formatMoney(budgetMax, currency)})`, val: budgetMax, min: 1000, max: 4000, step: 100, set: setBudgetMax },
                { label: `Gaming (${gaming}/10)`, val: gaming, min: 0, max: 10, step: 1, set: setGaming },
                { label: `Portability (${portability}/10)`, val: portability, min: 0, max: 10, step: 1, set: setPortability },
                { label: `Battery (${battery}/10)`, val: battery, min: 0, max: 10, step: 1, set: setBattery },
                { label: `Creator / Dev (${creator}/10)`, val: creator, min: 0, max: 10, step: 1, set: setCreator },
              ].map((s) => (
                <div key={s.label}>
                  <div className="text-xs font-bold mb-1">{s.label}</div>
                  <input type="range" min={s.min} max={s.max} step={s.step} value={s.val} onChange={(e) => s.set(Number(e.target.value))} className="w-full accent-indigo-500" />
                </div>
              ))}
            </div>

            <div className="lg:col-span-2 space-y-4">
              {aiMatches.map((m, idx) => {
                const dash = 138 - (138 * Math.min(100, m.score)) / 100;
                return (
                  <div key={m.variant.id} className="glass-card p-5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#101727] flex flex-col sm:flex-row gap-4 items-center justify-between">
                    <div className="flex items-center gap-4">
                      <div className="relative w-14 h-14 shrink-0">
                        <svg className="w-14 h-14 -rotate-90" viewBox="0 0 50 50">
                          <circle cx="25" cy="25" r="22" fill="none" stroke="currentColor" strokeWidth="4" className="text-slate-200 dark:text-slate-800" />
                          <circle cx="25" cy="25" r="22" fill="none" stroke={idx === 0 ? '#10B981' : '#6366F1'} strokeWidth="4" strokeDasharray="138" strokeDashoffset={dash} strokeLinecap="round" className="transition-all duration-500" />
                        </svg>
                        <span className="absolute inset-0 flex items-center justify-center text-xs font-black">{Math.round(m.score)}%</span>
                      </div>
                      <div>
                        <span className="text-[11px] font-extrabold text-emerald-400 uppercase">Rank #{idx + 1}</span>
                        <h3 className="text-lg font-extrabold">{m.laptop.brand} {m.laptop.model} ({m.variant.ramGb}GB)</h3>
                        <ul className="mt-1 space-y-0.5 text-xs text-slate-500 dark:text-slate-300">
                          {m.reasons.map((r) => <li key={r}>• {r}</li>)}
                        </ul>
                      </div>
                    </div>
                    <div className="flex flex-col items-end gap-2 shrink-0">
                      <div className="text-lg font-black text-cyan-400">{formatMoney(m.variant.price, currency)}</div>
                      <button
                        onClick={() => {
                          addToCart(m.laptop, m.variant);
                          notify(`Added ${m.laptop.model} to cart`);
                          setShowCart(true);
                        }}
                        className="px-4 py-2 rounded-xl bg-gradient-to-r from-indigo-600 to-blue-500 text-white text-xs font-bold"
                      >
                        Add to Cart
                      </button>
                    </div>
                  </div>
                );
              })}
            </div>
          </section>
        )}

        {tab === 'orders' && (
          <section className="animate-fade-up space-y-4">
            <h2 className="text-2xl font-black">{t.orders}</h2>
            {orders.length === 0 ? (
              <p className="text-sm text-slate-500">No orders placed yet.</p>
            ) : (
              orders.map((order) => {
                const steps: OrderStatus[] = ['PLACED', 'PAID', 'PACKED', 'SHIPPED', 'DELIVERED'];
                const activeIdx = steps.indexOf(order.status);
                return (
                  <div key={order.id} className="p-5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#101727]">
                    <div className="flex flex-wrap justify-between items-center gap-2 mb-3">
                      <div>
                        <span className="font-black">{order.id}</span>
                        <span className="ml-2 px-2.5 py-0.5 rounded-full text-xs font-bold uppercase bg-indigo-500/15 text-indigo-400">{order.paymentMethod}</span>
                        {order.raastRef && <span className="ml-2 font-mono text-xs text-cyan-400">Raast: {order.raastRef}</span>}
                      </div>
                      <span className="font-black text-emerald-400">{formatMoney(order.total, currency)}</span>
                    </div>
                    <div className="grid grid-cols-5 gap-2 text-center text-xs">
                      {steps.map((st, idx) => (
                        <div key={st} className={`py-2 rounded-xl font-bold ${idx <= activeIdx ? 'bg-emerald-500/20 text-emerald-400 border border-emerald-500/40' : 'bg-slate-100 dark:bg-slate-800 text-slate-400'}`}>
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
          <section className="animate-fade-up space-y-6">
            <div className="flex items-center gap-2">
              <ShieldCheck className="w-6 h-6 text-indigo-400" />
              <h2 className="text-2xl font-black">Admin Inventory & Order Control</h2>
            </div>
            <div className="rounded-2xl border border-slate-200 dark:border-slate-800 overflow-x-auto bg-white dark:bg-[#101727]">
              <table className="w-full text-sm text-left">
                <thead className="bg-slate-100 dark:bg-slate-800/70 text-xs uppercase">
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
                        <td className="p-3 font-semibold">{l.brand} {l.model} ({v.ramGb}GB)</td>
                        <td className="p-3 font-bold">{formatMoney(v.price, currency)}</td>
                        <td className="p-3 flex items-center gap-2">
                          <button onClick={() => updateStock(l.id, v.id, v.stock - 1)} className="px-2.5 py-0.5 rounded-lg bg-slate-200 dark:bg-slate-800">-</button>
                          <span className={v.stock <= 5 ? 'text-amber-400 font-black' : 'font-bold'}>{v.stock}</span>
                          <button onClick={() => updateStock(l.id, v.id, v.stock + 1)} className="px-2.5 py-0.5 rounded-lg bg-slate-200 dark:bg-slate-800">+</button>
                        </td>
                      </tr>
                    )),
                  )}
                </tbody>
              </table>
            </div>
            {orders.length > 0 && (
              <div className="space-y-2">
                {orders.map((o) => (
                  <div key={o.id} className="p-3 rounded-xl border border-slate-200 dark:border-slate-800 flex items-center justify-between">
                    <span className="font-mono text-sm font-bold">{o.id} ({o.paymentMethod})</span>
                    <select value={o.status} onChange={(e) => updateOrderStatus(o.id, e.target.value as OrderStatus)} className="px-3 py-1.5 rounded-lg bg-slate-100 dark:bg-slate-800 text-sm font-semibold">
                      {(['PLACED', 'PAID', 'PACKED', 'SHIPPED', 'DELIVERED'] as OrderStatus[]).map((st) => (
                        <option key={st} value={st}>{st}</option>
                      ))}
                    </select>
                  </div>
                ))}
              </div>
            )}
          </section>
        )}
      </main>

      {/* Configurator Modal */}
      {configLaptop && selectedVariant && (
        <div className="fixed inset-0 z-50 bg-black/75 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="animate-fade-up w-full max-w-lg rounded-3xl bg-white dark:bg-[#101727] border border-slate-200 dark:border-slate-700 p-6 shadow-2xl">
            <div className="flex justify-between items-start mb-4">
              <div>
                <div className="text-xs font-extrabold text-cyan-400 uppercase">{configLaptop.brand}</div>
                <h3 className="text-xl font-black">{configLaptop.model}</h3>
              </div>
              <button onClick={() => setConfigLaptop(null)}><X className="w-5 h-5" /></button>
            </div>
            <div className="space-y-3">
              {configLaptop.variants.map((v) => (
                <button
                  key={v.id}
                  onClick={() => setSelectedVariant(v)}
                  className={`w-full text-left p-4 rounded-2xl border transition ${
                    selectedVariant.id === v.id ? 'border-indigo-500 bg-indigo-500/10' : 'border-slate-200 dark:border-slate-700'
                  }`}
                >
                  <div className="flex justify-between font-extrabold">
                    <span>{v.ramGb}GB RAM · {v.storageGb >= 1024 ? `${v.storageGb / 1024}TB` : `${v.storageGb}GB`} SSD</span>
                    <span className="text-cyan-400">{formatMoney(v.price, currency)}</span>
                  </div>
                  <div className="text-xs text-slate-400 mt-1 flex items-center gap-1">
                    <Cpu className="w-3.5 h-3.5" /> {v.cpu} · {v.gpu}
                  </div>
                </button>
              ))}
            </div>
            <button
              onClick={() => {
                addToCart(configLaptop, selectedVariant);
                notify(`Added ${configLaptop.model} to cart`);
                setConfigLaptop(null);
                setShowCart(true);
              }}
              className="mt-5 w-full py-3.5 rounded-2xl bg-gradient-to-r from-indigo-600 to-cyan-500 text-white font-extrabold shadow-lg shadow-indigo-500/30"
            >
              Add to Cart — {formatMoney(selectedVariant.price, currency)}
            </button>
          </div>
        </div>
      )}

      {/* Comparator Modal with Winner Highlights */}
      {showCompare && (
        <div className="fixed inset-0 z-50 bg-black/75 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="animate-fade-up w-full max-w-4xl max-h-[85vh] overflow-auto rounded-3xl bg-white dark:bg-[#101727] border border-slate-200 dark:border-slate-700 p-6 shadow-2xl">
            <div className="flex justify-between items-center mb-4">
              <h3 className="text-lg font-black">Spec Showdown ({comparedLaptops.length}/4) — <span className="text-emerald-400">Green = Winner</span></h3>
              <button onClick={() => setShowCompare(false)}><X className="w-5 h-5" /></button>
            </div>
            <table className="w-full text-sm">
              <thead>
                <tr>
                  <th className="p-2 text-left text-slate-400">Spec</th>
                  {comparedLaptops.map((l) => (
                    <th key={l.id} className="p-2 text-left font-extrabold">{l.brand} {l.model}</th>
                  ))}
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-200 dark:divide-slate-800">
                <tr>
                  <td className="p-2 font-bold text-slate-400">Price</td>
                  {comparedLaptops.map((l) => <td key={l.id} className="p-2 font-bold">{formatMoney(l.variants[0].price, currency)}</td>)}
                </tr>
                <tr>
                  <td className="p-2 font-bold text-slate-400">RAM</td>
                  {comparedLaptops.map((l) => (
                    <td key={l.id} className={`p-2 font-bold ${l.variants[0].ramGb === bestRam ? 'text-emerald-400' : ''}`}>
                      {l.variants[0].ramGb}GB {l.variants[0].ramGb === bestRam ? '★' : ''}
                    </td>
                  ))}
                </tr>
                <tr>
                  <td className="p-2 font-bold text-slate-400">Display</td>
                  {comparedLaptops.map((l) => (
                    <td key={l.id} className={`p-2 font-bold ${l.variants[0].displayHz === bestHz ? 'text-emerald-400' : ''}`}>
                      {l.variants[0].displayIn}" {l.variants[0].displayHz}Hz {l.variants[0].panelType} {l.variants[0].displayHz === bestHz ? '★' : ''}
                    </td>
                  ))}
                </tr>
                <tr>
                  <td className="p-2 font-bold text-slate-400">Weight</td>
                  {comparedLaptops.map((l) => (
                    <td key={l.id} className={`p-2 font-bold ${l.variants[0].weightKg === lightestKg ? 'text-emerald-400' : ''}`}>
                      {l.variants[0].weightKg} kg {l.variants[0].weightKg === lightestKg ? '★' : ''}
                    </td>
                  ))}
                </tr>
                <tr>
                  <td className="p-2 font-bold text-slate-400">GPU</td>
                  {comparedLaptops.map((l) => <td key={l.id} className="p-2">{l.variants[0].gpu}</td>)}
                </tr>
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* Cart Drawer */}
      {showCart && (
        <div className="fixed inset-0 z-50 bg-black/70 backdrop-blur-sm flex justify-end">
          <div className="w-full max-w-md bg-white dark:bg-[#0D1321] h-full p-6 flex flex-col border-l border-slate-200 dark:border-slate-800 shadow-2xl">
            <div className="flex justify-between items-center mb-4">
              <h3 className="text-lg font-black">{t.yourCart} ({cartCount})</h3>
              <button onClick={() => setShowCart(false)}><X className="w-5 h-5" /></button>
            </div>
            <div className="flex-1 overflow-auto space-y-3">
              {cart.map((item) => (
                <div key={item.variant.id} className="p-3 rounded-2xl border border-slate-200 dark:border-slate-800 flex justify-between gap-3">
                  <div>
                    <div className="font-bold text-sm">{item.laptopName}</div>
                    <div className="text-xs text-slate-400">{item.variant.ramGb}GB / {item.variant.gpu}</div>
                    <div className="mt-2 flex items-center gap-2 text-xs">
                      <button onClick={() => updateQty(item.variant.id, -1)} className="px-2 py-0.5 rounded-lg bg-slate-200 dark:bg-slate-800">-</button>
                      <span className="font-bold">{item.qty}</span>
                      <button onClick={() => updateQty(item.variant.id, 1)} className="px-2 py-0.5 rounded-lg bg-slate-200 dark:bg-slate-800">+</button>
                      <button onClick={() => removeFromCart(item.variant.id)} className="text-rose-400 ml-2">Remove</button>
                    </div>
                  </div>
                  <div className="font-black text-sm text-cyan-400">{formatMoney(item.variant.price * item.qty, currency)}</div>
                </div>
              ))}

              <div className="pt-3 border-t border-slate-200 dark:border-slate-800">
                <div className="text-xs font-extrabold uppercase text-slate-400 mb-2">{t.paymentMethod}</div>
                <div className="grid grid-cols-1 gap-1.5">
                  {PK_GATEWAYS.map((gw) => (
                    <button
                      key={gw.id}
                      onClick={() => setPaymentMethod(gw.id)}
                      className={`px-3 py-2.5 rounded-xl border text-left text-xs flex justify-between items-center transition ${
                        paymentMethod === gw.id ? `${gw.accent} font-extrabold` : 'border-slate-200 dark:border-slate-800'
                      }`}
                    >
                      <span>{gw.label}</span>
                      <span className="text-[10px] px-2 py-0.5 rounded-md bg-black/20">{gw.badge}</span>
                    </button>
                  ))}
                </div>
                {codAdvancePkr > 0 && (
                  <div className="mt-2 p-2.5 rounded-xl bg-amber-500/10 border border-amber-500/30 text-[11px] text-amber-400">
                    {t.fbrWarning} Advance required: <strong>Rs. {codAdvancePkr.toLocaleString('en-PK')}</strong>
                  </div>
                )}
              </div>
            </div>

            <div className="pt-4 border-t border-slate-200 dark:border-slate-800 space-y-2.5">
              <div className="flex gap-2">
                <input value={promoInput} onChange={(e) => setPromoInput(e.target.value)} placeholder="VOLT10 / PRO200" className="flex-1 px-3 py-2 rounded-xl bg-slate-100 dark:bg-slate-800 text-xs" />
                <button onClick={() => setPromoMsg(applyPromo(promoInput).message)} className="px-3 py-2 rounded-xl bg-slate-800 dark:bg-slate-700 text-white text-xs font-bold">Apply</button>
              </div>
              {promoMsg && <div className="text-xs text-emerald-400 font-semibold">{promoMsg}</div>}
              <div className="flex justify-between font-black text-lg">
                <span>Total</span>
                <span>{formatMoney(finalTotalUsd, currency)}</span>
              </div>
              <button
                disabled={cart.length === 0}
                onClick={() => {
                  const o = placeOrder();
                  if (o) notify(`Order ${o.id} placed via ${o.paymentMethod.toUpperCase()}!`);
                  setShowCart(false);
                  setTab('orders');
                }}
                className="w-full py-3.5 rounded-2xl bg-gradient-to-r from-indigo-600 to-cyan-500 disabled:opacity-40 text-white font-extrabold shadow-lg shadow-indigo-500/25"
              >
                {t.checkoutBtn} ({paymentMethod.toUpperCase()})
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
