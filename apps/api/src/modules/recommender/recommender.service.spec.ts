import { describe, it, expect } from 'vitest';
import { RecommenderService, VariantCandidate } from './recommender.service';

const service = new RecommenderService();

const FIXTURES: VariantCandidate[] = [
  {
    id: 'v-gaming',
    sku: 'LEG-5080',
    brand: 'Lenovo',
    category: 'gaming',
    price: 2500,
    cpu: 'Intel Core Ultra 9 275HX',
    cpuCores: 24,
    gpu: 'NVIDIA RTX 5080 16GB',
    ramGb: 32,
    storageGb: 2048,
    displayIn: 16.0,
    displayHz: 240,
    panelType: 'OLED',
    weightKg: 2.55,
    batteryWh: 99,
  },
  {
    id: 'v-ultra',
    sku: 'X1C-13',
    brand: 'Lenovo',
    category: 'ultrabook',
    price: 1600,
    cpu: 'Intel Core Ultra 7 258V',
    cpuCores: 8,
    gpu: 'Intel Arc 140V Integrated',
    ramGb: 16,
    storageGb: 512,
    displayIn: 14.0,
    displayHz: 120,
    panelType: 'OLED',
    weightKg: 0.98,
    batteryWh: 57,
  },
  {
    id: 'v-expensive',
    sku: 'LEG-5090',
    brand: 'Lenovo',
    category: 'gaming',
    price: 3800,
    cpu: 'Intel Core Ultra 9 275HX',
    cpuCores: 24,
    gpu: 'NVIDIA RTX 5090 24GB',
    ramGb: 64,
    storageGb: 4096,
    displayIn: 16.0,
    displayHz: 240,
    panelType: 'OLED',
    weightKg: 2.62,
    batteryWh: 99,
  },
];

describe('RecommenderService', () => {
  it('ranks RTX gaming rig #1 when gaming=10', () => {
    const res = service.recommend(
      { budgetMax: 2800, gaming: 10, portability: 1, battery: 2, creator: 5 },
      FIXTURES,
    );
    expect(res[0].variantId).toBe('v-gaming');
    expect(res[0].matchReasons.some((r) => r.code === 'gpu_performance')).toBe(true);
  });

  it('ranks sub-1kg ultrabook #1 when portability=10', () => {
    const res = service.recommend(
      { budgetMax: 2800, gaming: 0, portability: 10, battery: 6, creator: 2 },
      FIXTURES,
    );
    expect(res[0].variantId).toBe('v-ultra');
  });

  it('hard-filters variants exceeding budgetMax * 1.1', () => {
    const res = service.recommend(
      { budgetMax: 2000, gaming: 5, portability: 5, battery: 5, creator: 5 },
      FIXTURES,
    );
    expect(res.map((r) => r.variantId)).toEqual(['v-ultra']);
  });

  it('is deterministic and concurrency-safe', async () => {
    const run = () =>
      service.recommend(
        { budgetMax: 2600, gaming: 7, portability: 4, battery: 5, creator: 8 },
        FIXTURES,
      );
    const results = await Promise.all(Array.from({ length: 20 }, () => Promise.resolve(run())));
    const baseline = JSON.stringify(results[0]);
    for (const r of results) {
      expect(JSON.stringify(r)).toBe(baseline);
    }
  });
});
