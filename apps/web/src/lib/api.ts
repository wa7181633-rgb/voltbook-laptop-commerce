// apps/web/src/lib/api.ts
// Typed API client with timeout & graceful fallback when VITE_API_URL is unset.

const API_BASE = import.meta.env.VITE_API_URL as string | undefined;

export interface CheckoutSessionPayload {
  orderId: string;
  items: Array<{
    name: string;
    sku: string;
    unitPriceUsd: number;
    qty: number;
  }>;
  discountUsd?: number;
}

export async function createStripeCheckoutSession(
  payload: CheckoutSessionPayload,
): Promise<{ checkoutUrl: string } | null> {
  if (!API_BASE) return null;

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 10_000);

  try {
    const res = await fetch(`${API_BASE}/api/payments/checkout-session`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
      signal: controller.signal,
    });
    if (!res.ok) throw new Error(`Stripe checkout failed (${res.status})`);
    const json = (await res.json()) as { data?: { checkoutUrl: string } };
    return json.data ?? null;
  } finally {
    clearTimeout(timer);
  }
}
