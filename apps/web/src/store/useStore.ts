import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { INITIAL_CATALOG, Laptop, Variant } from '../data/catalog';
import { CurrencyCode, LangCode, PaymentMethod } from '../lib/i18n';

export type OrderStatus = 'PLACED' | 'PAID' | 'PACKED' | 'SHIPPED' | 'DELIVERED';

export interface CartItem {
  laptopId: string;
  laptopName: string;
  image: string;
  variant: Variant;
  qty: number;
}

export interface OrderRecord {
  id: string;
  createdAt: string;
  status: OrderStatus;
  paymentMethod: PaymentMethod;
  raastRef?: string;
  items: CartItem[];
  subtotal: number;
  discount: number;
  total: number;
  promoCode?: string;
}

interface StoreState {
  darkMode: boolean;
  currency: CurrencyCode;
  lang: LangCode;
  paymentMethod: PaymentMethod;
  catalog: Laptop[];
  cart: CartItem[];
  wishlist: string[];
  compareIds: string[];
  promoCode: string;
  orders: OrderRecord[];
  toggleTheme: () => void;
  toggleCurrency: () => void;
  toggleLang: () => void;
  setPaymentMethod: (method: PaymentMethod) => void;
  addToCart: (laptop: Laptop, variant: Variant) => void;
  updateQty: (variantId: string, delta: number) => void;
  removeFromCart: (variantId: string) => void;
  toggleWishlist: (laptopId: string) => void;
  toggleCompare: (laptopId: string) => void;
  clearCompare: () => void;
  applyPromo: (code: string) => { ok: boolean; message: string };
  placeOrder: () => OrderRecord | null;
  updateStock: (laptopId: string, variantId: string, stock: number) => void;
  updateOrderStatus: (orderId: string, status: OrderStatus) => void;
}

export const useStore = create<StoreState>()(
  persist(
    (set, get) => ({
      darkMode: true,
      currency: 'PKR',
      lang: 'en',
      paymentMethod: 'jazzcash',
      catalog: INITIAL_CATALOG,
      cart: [],
      wishlist: [],
      compareIds: ['lap-g16', 'lap-mbp14'],
      promoCode: '',
      orders: [],

      toggleTheme: () =>
        set((s) => {
          const next = !s.darkMode;
          document.documentElement.classList.toggle('dark', next);
          return { darkMode: next };
        }),

      toggleCurrency: () =>
        set((s) => ({ currency: s.currency === 'PKR' ? 'USD' : 'PKR' })),

      toggleLang: () =>
        set((s) => {
          const next: LangCode = s.lang === 'en' ? 'ur' : 'en';
          document.documentElement.dir = next === 'ur' ? 'rtl' : 'ltr';
          return { lang: next };
        }),

      setPaymentMethod: (paymentMethod) => set({ paymentMethod }),

      addToCart: (laptop, variant) =>
        set((s) => {
          const existing = s.cart.find((c) => c.variant.id === variant.id);
          if (existing) {
            return {
              cart: s.cart.map((c) =>
                c.variant.id === variant.id ? { ...c, qty: c.qty + 1 } : c,
              ),
            };
          }
          return {
            cart: [
              ...s.cart,
              {
                laptopId: laptop.id,
                laptopName: `${laptop.brand} ${laptop.model}`,
                image: laptop.image,
                variant,
                qty: 1,
              },
            ],
          };
        }),

      updateQty: (variantId, delta) =>
        set((s) => ({
          cart: s.cart
            .map((c) => (c.variant.id === variantId ? { ...c, qty: c.qty + delta } : c))
            .filter((c) => c.qty > 0),
        })),

      removeFromCart: (variantId) =>
        set((s) => ({ cart: s.cart.filter((c) => c.variant.id !== variantId) })),

      toggleWishlist: (laptopId) =>
        set((s) => ({
          wishlist: s.wishlist.includes(laptopId)
            ? s.wishlist.filter((id) => id !== laptopId)
            : [...s.wishlist, laptopId],
        })),

      toggleCompare: (laptopId) =>
        set((s) => {
          if (s.compareIds.includes(laptopId)) {
            return { compareIds: s.compareIds.filter((id) => id !== laptopId) };
          }
          if (s.compareIds.length >= 4) return s;
          return { compareIds: [...s.compareIds, laptopId] };
        }),

      clearCompare: () => set({ compareIds: [] }),

      applyPromo: (code) => {
        const clean = code.trim().toUpperCase();
        const subtotal = get().cart.reduce((sum, i) => sum + i.variant.price * i.qty, 0);
        if (clean === 'VOLT10' && subtotal >= 500) {
          set({ promoCode: 'VOLT10' });
          return { ok: true, message: '10% discount applied (VOLT10)' };
        }
        if (clean === 'PRO200' && subtotal >= 1500) {
          set({ promoCode: 'PRO200' });
          return { ok: true, message: '$200 flat discount applied (PRO200)' };
        }
        set({ promoCode: '' });
        return { ok: false, message: 'Try VOLT10 (min $500) or PRO200 (min $1,500)' };
      },

      placeOrder: () => {
        const s = get();
        if (s.cart.length === 0) return null;
        const subtotal = s.cart.reduce((sum, i) => sum + i.variant.price * i.qty, 0);
        const discount =
          s.promoCode === 'VOLT10'
            ? Math.round(subtotal * 0.1)
            : s.promoCode === 'PRO200' && subtotal >= 1500
              ? 200
              : 0;
        const id = `VB-${Math.floor(100000 + Math.random() * 900000)}`;
        const order: OrderRecord = {
          id,
          createdAt: new Date().toLocaleString(),
          status: s.paymentMethod === 'cod' ? 'PLACED' : 'PAID',
          paymentMethod: s.paymentMethod,
          raastRef:
            s.paymentMethod === 'raast'
              ? `LPT-${id.replace('-', '')}-${Math.random().toString(16).slice(2, 8).toUpperCase()}`
              : undefined,
          items: s.cart,
          subtotal,
          discount,
          total: Math.max(0, subtotal - discount),
          promoCode: s.promoCode || undefined,
        };
        set({
          orders: [order, ...s.orders],
          cart: [],
          promoCode: '',
        });
        return order;
      },

      updateStock: (laptopId, variantId, stock) =>
        set((s) => ({
          catalog: s.catalog.map((l) =>
            l.id !== laptopId
              ? l
              : {
                  ...l,
                  variants: l.variants.map((v) =>
                    v.id === variantId ? { ...v, stock: Math.max(0, stock) } : v,
                  ),
                },
          ),
        })),

      updateOrderStatus: (orderId, status) =>
        set((s) => ({
          orders: s.orders.map((o) => (o.id === orderId ? { ...o, status } : o)),
        })),
    }),
    { name: 'voltbook-store-v2-pk' },
  ),
);
