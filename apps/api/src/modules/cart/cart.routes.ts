import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../../config/prisma';

export const cartRouter = Router();

const PromoSchema = z.object({
  code: z.string().trim().min(2).max(32),
  subtotal: z.number().nonnegative(),
});

cartRouter.post('/promo', async (req, res, next) => {
  try {
    const { code, subtotal } = PromoSchema.parse(req.body);
    const promo = await prisma.promoCode.findUnique({
      where: { code: code.toUpperCase() },
    });
    if (!promo) {
      res.status(404).json({ error: 'Invalid promo code' });
      return;
    }
    if (promo.expiresAt && promo.expiresAt < new Date()) {
      res.status(400).json({ error: 'Promo code has expired' });
      return;
    }
    if (promo.maxUses && promo.usedCount >= promo.maxUses) {
      res.status(400).json({ error: 'Promo code usage limit reached' });
      return;
    }
    if (promo.minSpend && subtotal < promo.minSpend) {
      res.status(400).json({ error: `Minimum spend of $${promo.minSpend} required` });
      return;
    }
    const discount =
      promo.type === 'PERCENT'
        ? Math.round(subtotal * (promo.value / 100) * 100) / 100
        : Math.min(subtotal, promo.value);

    res.json({
      data: {
        code: promo.code,
        type: promo.type,
        value: promo.value,
        discount,
        finalTotal: Math.max(0, subtotal - discount),
      },
    });
  } catch (err) {
    next(err);
  }
});
