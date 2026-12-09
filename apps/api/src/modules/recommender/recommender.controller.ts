import { Request, Response, NextFunction } from 'express';
import { z } from 'zod';
import { RecommenderService } from './recommender.service';
import { prisma } from '../../config/prisma';

const WeightSchema = z.number().int().min(0).max(10);

export const RecommendBodySchema = z.object({
  budgetMax: z.number().positive().finite(),
  gaming: WeightSchema,
  portability: WeightSchema,
  battery: WeightSchema,
  creator: WeightSchema,
  preferredBrands: z.array(z.string().min(1)).max(10).optional(),
  topN: z.number().int().min(1).max(50).optional(),
});

const service = new RecommenderService();

export async function recommendHandler(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const body = RecommendBodySchema.parse(req.body);
    const rows = await prisma.variant.findMany({
      where: { price: { lte: body.budgetMax * 1.1 }, stock: { gt: 0 } },
      include: { laptop: true },
      take: 500,
    });

    const candidates = rows.map((r) => ({
      id: r.id,
      sku: r.sku,
      brand: r.laptop.brand,
      category: r.laptop.category,
      price: Number(r.price),
      cpu: r.cpu,
      cpuCores: r.cpuCores,
      gpu: r.gpu,
      ramGb: r.ramGb,
      storageGb: r.storageGb,
      displayIn: r.displayIn,
      displayHz: r.displayHz,
      panelType: r.panelType,
      weightKg: r.weightKg,
      batteryWh: r.batteryWh,
    }));

    const matches = service.recommend(body, candidates, { topN: body.topN });
    res.status(200).json({ data: matches });
  } catch (err) {
    next(err);
  }
}
