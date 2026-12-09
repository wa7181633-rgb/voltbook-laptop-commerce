// apps/web/src/lib/i18n.ts
// Bilingual English / Urdu (RTL) strings & PKR/USD currency formatting.

export type CurrencyCode = 'PKR' | 'USD';
export type LangCode = 'en' | 'ur';
export type PaymentMethod = 'jazzcash' | 'easypaisa' | 'raast' | 'cod' | 'stripe';

export const USD_TO_PKR_RATE = 278.5;
export const FBR_COD_CAP_PKR = 200_000;

export function formatMoney(usdAmount: number, currency: CurrencyCode): string {
  if (currency === 'PKR') {
    const pkr = Math.round(usdAmount * USD_TO_PKR_RATE);
    return `Rs. ${pkr.toLocaleString('en-PK')}`;
  }
  return `$${Math.round(usdAmount).toLocaleString('en-US')}`;
}

export function usdToPkr(usdAmount: number): number {
  return Math.round(usdAmount * USD_TO_PKR_RATE);
}

export const STRINGS: Record<LangCode, Record<string, string>> = {
  en: {
    storefront: 'Storefront',
    advisor: 'AI Advisor',
    orders: 'Orders',
    admin: 'Admin',
    compare: 'Compare',
    heroTitle: 'Flagship Laptops, Engineered to Spec',
    heroSub: 'Filter by silicon, compare up to 4 machines, or pay via JazzCash, EasyPaisa, Raast & COD across Pakistan.',
    launchAdvisor: 'Launch AI Laptop Advisor',
    startingAt: 'Starting at',
    configure: 'Configure',
    yourCart: 'Your Cart',
    paymentMethod: 'Pakistan Payment Method',
    checkoutBtn: 'Place Order & Track',
    fbrWarning: 'FBR Rule: Orders above Rs. 200,000 require digital advance deposit for COD.',
  },
  ur: {
    storefront: 'اسٹور',
    advisor: 'اے آئی ایڈوائزر',
    orders: 'آرڈرز',
    admin: 'ایڈمن',
    compare: 'موازنہ',
    heroTitle: 'پاکستان کا جدید لیپ ٹاپ اسٹور',
    heroSub: 'سی پی یو اور جی پی یو فلٹر کریں، 4 لیپ ٹاپس کا موازنہ کریں، اور جاز کیش، ایزی پیسہ، راست یا کیش آن ڈیلیوری سے ادائیگی کریں۔',
    launchAdvisor: 'اے آئی لیپ ٹاپ ایڈوائزر کھولیں',
    startingAt: 'ابتدائی قیمت',
    configure: 'کنفیگر کریں',
    yourCart: 'آپ کی کارٹ',
    paymentMethod: 'ادائیگی کا طریقہ (پاکستان)',
    checkoutBtn: 'آرڈر کنفرم کریں',
    fbrWarning: 'ایف بی آر قانون: 200,000 روپے سے زائد کے آرڈر پر کیش آن ڈیلیوری کے لیے ایڈوانس ڈپازٹ لازمی ہے۔',
  },
};
