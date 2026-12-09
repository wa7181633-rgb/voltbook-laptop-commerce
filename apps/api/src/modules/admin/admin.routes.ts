import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../../config/prisma';
import { requireAuth, requireAdmin } from '../../middleware/security';

export const adminRouter = Router();

adminRouter.use(requireAuth, requireAdmin);

adminRouter.get('/stats', async (_req, res, next) => {
  try {
    const [orders, lowStockVariants, laptopCount] = await Promise.all([
      prisma.order.findMany({ orderBy: { createdAt: 'desc' }, take: 50 }),
      prisma.variant.findMany({ where: { stock: { lte: 5 } }, include: { laptop: true } }),
      prisma.laptop.count(),
    ]);

    const revenue = orders
      .filter((o) => o.status !== 'CANCELLED')
      .reduce((acc, o) => acc + o.total, 0);

    res.json({
      data: {
        totalRevenue: Math.round(revenue * 100) / 100,
        orderCount: orders.length,
        laptopCount,
        lowStockCount: lowStockVariants.length,
        lowStockVariants,
      },
    });
  } catch (err) {
    next(err);
  }
});

adminRouter.patch('/variants/:id/stock', async (req, res, next) => {
  try {
    const { stock } = z.object({ stock: z.number().int().min(0).max(10000) }).parse(req.body);
    const updated = await prisma.variant.update({
      where: { id: String(req.params.id) },
      data: { stock },
    });
    res.json({ data: updated });
  } catch (err) {
    next(err);
  }
});
