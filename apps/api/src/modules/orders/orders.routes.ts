import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../../config/prisma';
import { requireAuth, requireAdmin, AuthedRequest } from '../../middleware/security';

export const ordersRouter = Router();

const CreateOrderSchema = z.object({
  items: z
    .array(
      z.object({
        variantId: z.string().min(1),
        qty: z.number().int().min(1).max(10),
      }),
    )
    .min(1),
  promoCode: z.string().trim().optional(),
  address: z.object({
    fullName: z.string().min(2),
    phone: z.string().min(7),
    street: z.string().min(4),
    city: z.string().min(2),
    country: z.string().min(2),
  }),
});

ordersRouter.post('/', async (req: AuthedRequest, res, next) => {
  try {
    const body = CreateOrderSchema.parse(req.body);

    const order = await prisma.$transaction(async (tx) => {
      let subtotal = 0;
      const lineItems: { variantId: string; qty: number; unitPrice: number }[] = [];

      for (const item of body.items) {
        const variant = await tx.variant.findUnique({ where: { id: item.variantId } });
        if (!variant) throw Object.assign(new Error(`Variant ${item.variantId} not found`), { statusCode: 404 });
        if (variant.stock < item.qty) {
          throw Object.assign(new Error(`Insufficient stock for SKU ${variant.sku}`), { statusCode: 409 });
        }

        await tx.variant.update({
          where: { id: variant.id },
          data: { stock: { decrement: item.qty } },
        });

        subtotal += variant.price * item.qty;
        lineItems.push({ variantId: variant.id, qty: item.qty, unitPrice: variant.price });
      }

      let discount = 0;
      let appliedCode: string | undefined;
      if (body.promoCode) {
        const promo = await tx.promoCode.findUnique({
          where: { code: body.promoCode.toUpperCase() },
        });
        if (promo && (!promo.minSpend || subtotal >= promo.minSpend)) {
          discount =
            promo.type === 'PERCENT'
              ? Math.round(subtotal * (promo.value / 100) * 100) / 100
              : Math.min(subtotal, promo.value);
          appliedCode = promo.code;
          await tx.promoCode.update({
            where: { id: promo.id },
            data: { usedCount: { increment: 1 } },
          });
        }
      }

      return tx.order.create({
        data: {
          userId: req.user?.userId,
          status: 'PLACED',
          subtotal,
          discount,
          total: Math.max(0, subtotal - discount),
          promoCode: appliedCode,
          addressJson: JSON.stringify(body.address),
          items: { create: lineItems },
        },
        include: { items: { include: { variant: true } } },
      });
    });

    res.status(201).json({ data: order });
  } catch (err) {
    next(err);
  }
});

ordersRouter.get('/:id', async (req, res, next) => {
  try {
    const order = await prisma.order.findUnique({
      where: { id: String(req.params.id) },
      include: { items: { include: { variant: { include: { laptop: true } } } } },
    });
    if (!order) {
      res.status(404).json({ error: 'Order not found' });
      return;
    }
    res.json({ data: order });
  } catch (err) {
    next(err);
  }
});

const StatusPatchSchema = z.object({
  status: z.enum(['PLACED', 'PAID', 'PACKED', 'SHIPPED', 'DELIVERED', 'CANCELLED']),
});

ordersRouter.patch('/:id/status', requireAuth, requireAdmin, async (req, res, next) => {
  try {
    const { status } = StatusPatchSchema.parse(req.body);
    const updated = await prisma.order.update({
      where: { id: String(req.params.id) },
      data: { status },
    });
    res.json({ data: updated });
  } catch (err) {
    next(err);
  }
});
