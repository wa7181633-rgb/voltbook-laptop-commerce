// apps/api/src/modules/payments/stripe.routes.ts
// Production Stripe Checkout Session + HMAC-verified Webhook handler.

import express, { Router } from 'express';
import Stripe from 'stripe';
import { z } from 'zod';
import { prisma } from '../../config/prisma';
import { env } from '../../config/env';

export const stripeRouter = Router();

const getStripe = (): Stripe => {
  if (!env.stripeSecretKey) {
    throw Object.assign(new Error('STRIPE_SECRET_KEY is not configured'), { statusCode: 503 });
  }
  return new Stripe(env.stripeSecretKey);
};

const CheckoutBodySchema = z.object({
  orderId: z.string().min(1),
  items: z
    .array(
      z.object({
        name: z.string().min(1),
        sku: z.string().min(1),
        unitPriceUsd: z.number().positive(),
        qty: z.number().int().min(1).max(10),
      }),
    )
    .min(1),
  discountUsd: z.number().nonnegative().optional(),
});

stripeRouter.post('/checkout-session', express.json(), async (req, res, next) => {
  try {
    const body = CheckoutBodySchema.parse(req.body);
    const stripe = getStripe();

    const session = await stripe.checkout.sessions.create({
      mode: 'payment',
      payment_method_types: ['card'],
      metadata: { orderId: body.orderId },
      line_items: body.items.map((item) => ({
        quantity: item.qty,
        price_data: {
          currency: 'usd',
          unit_amount: Math.round(item.unitPriceUsd * 100),
          product_data: {
            name: item.name,
            description: `SKU: ${item.sku}`,
          },
        },
      })),
      success_url: `${env.frontendUrl}/?checkout=success&order=${encodeURIComponent(body.orderId)}`,
      cancel_url: `${env.frontendUrl}/?checkout=cancelled&order=${encodeURIComponent(body.orderId)}`,
    });

    res.status(201).json({
      data: {
        sessionId: session.id,
        checkoutUrl: session.url,
      },
    });
  } catch (err) {
    next(err);
  }
});

// Webhook MUST receive raw Buffer body for Stripe signature verification
stripeRouter.post(
  '/webhook',
  express.raw({ type: 'application/json' }),
  async (req, res, next) => {
    try {
      const signature = req.headers['stripe-signature'];
      if (typeof signature !== 'string' || !env.stripeWebhookSecret) {
        res.status(400).json({ error: 'Missing Stripe webhook signature or secret' });
        return;
      }

      const stripe = getStripe();
      const event = stripe.webhooks.constructEvent(
        req.body as Buffer,
        signature,
        env.stripeWebhookSecret,
      );

      if (event.type === 'checkout.session.completed') {
        const session = event.data.object as Stripe.Checkout.Session;
        const orderId = session.metadata?.orderId;
        if (orderId) {
          // Idempotent transition PLACED -> PAID
          await prisma.order.updateMany({
            where: { id: orderId, status: 'PLACED' },
            data: { status: 'PAID' },
          });
        }
      }

      res.json({ received: true });
    } catch (err) {
      next(err);
    }
  },
);
