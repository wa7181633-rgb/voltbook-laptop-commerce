import { Router } from 'express';
import { prisma } from '../../config/prisma';
import { recommendHandler } from '../recommender/recommender.controller';

export const laptopsRouter = Router();

laptopsRouter.get('/', async (req, res, next) => {
  try {
    const { brand, category, gpu, ramMin, priceMin, priceMax, q } = req.query;
    const laptops = await prisma.laptop.findMany({
      where: {
        ...(brand ? { brand: { equals: String(brand) } } : {}),
        ...(category ? { category: { equals: String(category) } } : {}),
        ...(q
          ? {
              OR: [
                { model: { contains: String(q) } },
                { brand: { contains: String(q) } },
                { description: { contains: String(q) } },
              ],
            }
          : {}),
      },
      include: { variants: true, reviews: true },
      orderBy: { basePrice: 'asc' },
    });

    const filtered = laptops
      .map((l) => ({
        ...l,
        images: JSON.parse(l.imagesJson) as string[],
        variants: l.variants.filter((v) => {
          if (ramMin && v.ramGb < Number(ramMin)) return false;
          if (priceMin && v.price < Number(priceMin)) return false;
          if (priceMax && v.price > Number(priceMax)) return false;
          if (gpu && !v.gpu.toLowerCase().includes(String(gpu).toLowerCase())) return false;
          return true;
        }),
      }))
      .filter((l) => l.variants.length > 0);

    res.json({ data: filtered });
  } catch (err) {
    next(err);
  }
});

laptopsRouter.get('/compare', async (req, res, next) => {
  try {
    const ids = String(req.query.ids ?? '')
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean)
      .slice(0, 4);

    if (ids.length < 2) {
      res.status(400).json({ error: 'Provide 2 to 4 laptop IDs via ?ids=a,b' });
      return;
    }

    const laptops = await prisma.laptop.findMany({
      where: { id: { in: ids } },
      include: { variants: true },
    });

    res.json({
      data: laptops.map((l) => ({ ...l, images: JSON.parse(l.imagesJson) as string[] })),
    });
  } catch (err) {
    next(err);
  }
});

laptopsRouter.get('/:slug', async (req, res, next) => {
  try {
    const laptop = await prisma.laptop.findUnique({
      where: { slug: String(req.params.slug) },
      include: { variants: true, reviews: true },
    });
    if (!laptop) {
      res.status(404).json({ error: 'Laptop not found' });
      return;
    }
    res.json({ data: { ...laptop, images: JSON.parse(laptop.imagesJson) as string[] } });
  } catch (err) {
    next(err);
  }
});

laptopsRouter.post('/recommender/score', recommendHandler);
