/**
 * AI Laptop Recommender — scoring engine.
 * Co-authored by DeepSeek (core architecture & deterministic sub-scoring)
 * and Gemini (weight-normalization fix + 2026 RTX 50 / M4 / Core Ultra 200 benchmarks).
 *
 * Pure, dependency-free, deterministic, concurrency-safe.
 */

export interface RecommenderWeights {
  budgetMax: number;
  gaming: number;
  portability: number;
  battery: number;
  creator: number;
  preferredBrands?: readonly string[];
}

export interface VariantCandidate {
  id: string;
  sku: string;
  brand: string;
  category: string;
  price: number;
  cpu: string;
  cpuCores: number;
  gpu: string;
  ramGb: number;
  storageGb: number;
  displayIn: number;
  displayHz: number;
  panelType: string;
  weightKg: number;
  batteryWh: number;
}

export type MatchReasonCode =
  | 'gpu_performance'
  | 'cpu_performance'
  | 'display_quality'
  | 'portability'
  | 'battery_life'
  | 'memory'
  | 'storage'
  | 'budget_fit'
  | 'brand_match';

export interface MatchReason {
  code: MatchReasonCode;
  text: string;
}

export interface SubScores {
  cpu: number;
  gpu: number;
  display: number;
  portability: number;
  battery: number;
  memory: number;
  storage: number;
  budgetFit: number;
}

export interface RankedMatch {
  variantId: string;
  sku: string;
  brand: string;
  matchScore: number;
  matchReasons: MatchReason[];
  breakdown: SubScores;
}

export interface RecommendOptions {
  topN?: number;
}

interface BenchmarkEntry {
  readonly pattern: RegExp;
  readonly score: number;
  readonly label: string;
}

const CPU_BENCHMARKS: readonly BenchmarkEntry[] = [
  { pattern: /\b(ultra\s*9|ryzen\s*(ai\s*)?9|m4\s*max|m3\s*max|i9)\b/i, score: 1.0, label: 'flagship CPU' },
  { pattern: /\b(ultra\s*7|ryzen\s*(ai\s*)?7|i7|m4\s*pro|m3\s*pro)\b/i, score: 0.85, label: 'high-end CPU' },
  { pattern: /\b(ultra\s*5|ryzen\s*5|i5|m4|m3|m2)\b/i, score: 0.65, label: 'mainstream CPU' },
  { pattern: /\b(i3|ryzen\s*3|celeron|pentium|athlon)\b/i, score: 0.35, label: 'entry CPU' },
];

const GPU_BENCHMARKS: readonly BenchmarkEntry[] = [
  { pattern: /\b(rtx\s*5090|rtx\s*5080|rtx\s*4090|rtx\s*4080)\b/i, score: 1.0, label: 'top-tier discrete GPU' },
  { pattern: /\b(rtx\s*5070|rtx\s*4070|rtx\s*3080|m4\s*max)\b/i, score: 0.9, label: 'high-end discrete GPU' },
  { pattern: /\b(rtx\s*5060|rtx\s*4060|rtx\s*3060|rx\s*7600|m4\s*pro)\b/i, score: 0.75, label: 'mid-range discrete GPU' },
  { pattern: /\b(rtx\s*5050|rtx\s*4050|gtx\s*1660|rx\s*6600)\b/i, score: 0.55, label: 'entry discrete GPU' },
  { pattern: /\b(radeon\s*890m|radeon\s*880m|radeon\s*780m|arc\s*140v|m3\s*max)\b/i, score: 0.45, label: 'powerful integrated GPU' },
  { pattern: /\b(radeon\s*760m|iris\s*xe|intel\s*xe|m3|m2)\b/i, score: 0.28, label: 'integrated GPU' },
  { pattern: /integrated/i, score: 0.2, label: 'integrated graphics' },
];

const PANEL_BENCHMARKS: readonly BenchmarkEntry[] = [
  { pattern: /mini-?led/i, score: 1.0, label: 'Mini-LED panel' },
  { pattern: /oled/i, score: 0.95, label: 'OLED panel' },
  { pattern: /ips/i, score: 0.65, label: 'IPS panel' },
  { pattern: /va/i, score: 0.5, label: 'VA panel' },
  { pattern: /tn/i, score: 0.3, label: 'TN panel' },
];

const RAM_CEILING_GB = 64;
const STORAGE_CEILING_GB = 4096;
const REFRESH_CEILING_HZ = 240;
const WEIGHT_FLOOR_KG = 1.0;
const WEIGHT_CEILING_KG = 3.0;
const BATTERY_FLOOR_WH = 40;
const BATTERY_CEILING_WH = 100;
const BUDGET_SWEET_SPOT_RATIO = 0.85;
const BUDGET_OVERRUN_TOLERANCE = 0.1;
const BRAND_BONUS = 1.0;
const TOP_N_DEFAULT = 10;
const REASONS_COUNT = 3;

const clamp01 = (n: number): number => (n < 0 ? 0 : n > 1 ? 1 : n);
const round1 = (n: number): number => Math.round(n * 10) / 10;

const lerpNorm = (value: number, floor: number, ceiling: number): number =>
  ceiling === floor ? 0 : clamp01((value - floor) / (ceiling - floor));

const invLerpNorm = (value: number, floor: number, ceiling: number): number =>
  ceiling === floor ? 0 : clamp01((ceiling - value) / (ceiling - floor));

const matchBenchmark = (
  raw: string,
  table: readonly BenchmarkEntry[],
  fallback = 0.2,
): BenchmarkEntry => {
  for (const entry of table) {
    if (entry.pattern.test(raw)) return entry;
  }
  return { pattern: /.*/, score: fallback, label: 'standard hardware' };
};

const scoreCpu = (v: VariantCandidate): number => {
  const b = matchBenchmark(v.cpu, CPU_BENCHMARKS);
  const coreBonus = (lerpNorm(v.cpuCores, 4, 16) - 0.5) * 0.2;
  return clamp01(b.score + coreBonus);
};

const scoreGpu = (v: VariantCandidate): number => matchBenchmark(v.gpu, GPU_BENCHMARKS).score;

const scoreDisplay = (v: VariantCandidate): number => {
  const panel = matchBenchmark(v.panelType, PANEL_BENCHMARKS, 0.5);
  const hzScore = lerpNorm(v.displayHz, 60, REFRESH_CEILING_HZ);
  return clamp01(panel.score * 0.7 + hzScore * 0.3);
};

const scorePortability = (v: VariantCandidate): number => {
  const weightScore = invLerpNorm(v.weightKg, WEIGHT_FLOOR_KG, WEIGHT_CEILING_KG);
  const sizeScore = invLerpNorm(v.displayIn, 13, 18);
  return clamp01(weightScore * 0.7 + sizeScore * 0.3);
};

const scoreBattery = (v: VariantCandidate): number => {
  const whScore = lerpNorm(v.batteryWh, BATTERY_FLOOR_WH, BATTERY_CEILING_WH);
  const drainPenalty = lerpNorm(v.weightKg, WEIGHT_FLOOR_KG, WEIGHT_CEILING_KG) * 0.15;
  return clamp01(whScore - drainPenalty);
};

const scoreBudgetFit = (price: number, budgetMax: number): number => {
  if (price <= 0 || budgetMax <= 0) return 0;
  if (price > budgetMax * (1 + BUDGET_OVERRUN_TOLERANCE)) return 0;
  const sweet = budgetMax * BUDGET_SWEET_SPOT_RATIO;
  if (price <= sweet) return clamp01(0.7 + 0.3 * (price / sweet));
  return clamp01(1 - (price - sweet) / (budgetMax * (1 + BUDGET_OVERRUN_TOLERANCE) - sweet));
};

interface NormalizedWeights {
  cpu: number;
  gpu: number;
  display: number;
  portability: number;
  battery: number;
  memory: number;
  storage: number;
  budget: number;
}

const normalizeWeights = (w: RecommenderWeights): NormalizedWeights => {
  const clampW = (n: number): number => (Number.isFinite(n) ? Math.min(10, Math.max(0, n)) : 0);

  const gaming = clampW(w.gaming);
  const portability = clampW(w.portability);
  const battery = clampW(w.battery);
  const creator = clampW(w.creator);

  const gpu = gaming * 0.75 + creator * 0.25;
  const cpu = gaming * 0.3 + creator * 0.6 + 0.5;
  const display = gaming * 0.4 + creator * 0.5;
  const memory = gaming * 0.3 + creator * 0.5;
  const storage = creator * 0.3 + 0.2;
  const budget = 1.5 + (10 - Math.max(gaming, portability, battery, creator)) * 0.15;

  // All 8 axes normalized over `total` so the weight vector sums strictly to 1.0
  const total =
    gpu + cpu + display + memory + storage + budget + portability + battery || 1;

  return {
    cpu: cpu / total,
    gpu: gpu / total,
    display: display / total,
    portability: portability / total,
    battery: battery / total,
    memory: memory / total,
    storage: storage / total,
    budget: budget / total,
  };
};

interface Contribution {
  code: MatchReasonCode;
  weight: number;
  text: string;
}

const buildContributions = (
  v: VariantCandidate,
  sub: SubScores,
  w: NormalizedWeights,
  budgetMax: number,
  brandMatched: boolean,
): Contribution[] => {
  const pct = (n: number): string => `${Math.round(n * 100)}%`;
  const headroom = Math.max(0, budgetMax - v.price);
  const list: Contribution[] = [
    {
      code: 'gpu_performance',
      weight: sub.gpu * w.gpu,
      text: `${v.gpu} (${pct(sub.gpu)} GPU tier) for gaming & rendering`,
    },
    {
      code: 'cpu_performance',
      weight: sub.cpu * w.cpu,
      text: `${v.cpu} (${v.cpuCores}-core) — ${pct(sub.cpu)} CPU score`,
    },
    {
      code: 'display_quality',
      weight: sub.display * w.display,
      text: `${v.displayIn}" ${v.displayHz}Hz ${v.panelType} display (${pct(sub.display)})`,
    },
    {
      code: 'portability',
      weight: sub.portability * w.portability,
      text: `Lightweight ${v.weightKg.toFixed(2)}kg chassis (${pct(sub.portability)} portability)`,
    },
    {
      code: 'battery_life',
      weight: sub.battery * w.battery,
      text: `${v.batteryWh}Wh battery endurance (${pct(sub.battery)})`,
    },
    {
      code: 'memory',
      weight: sub.memory * w.memory,
      text: `${v.ramGb}GB high-speed RAM for heavy multitasking`,
    },
    {
      code: 'storage',
      weight: sub.storage * w.storage,
      text: `${v.storageGb >= 1024 ? `${v.storageGb / 1024}TB` : `${v.storageGb}GB`} NVMe SSD storage`,
    },
    {
      code: 'budget_fit',
      weight: sub.budgetFit * w.budget,
      text: `$${v.price.toFixed(0)} leaves $${headroom.toFixed(0)} headroom under your $${budgetMax.toFixed(0)} budget`,
    },
  ];

  if (brandMatched) {
    list.push({
      code: 'brand_match',
      weight: BRAND_BONUS * 0.15,
      text: `Matches your preferred brand (${v.brand})`,
    });
  }

  return list.sort((a, b) => b.weight - a.weight);
};

export class RecommenderService {
  recommend(
    weights: RecommenderWeights,
    candidates: readonly VariantCandidate[],
    options: RecommendOptions = {},
  ): readonly RankedMatch[] {
    const topN = Math.max(1, options.topN ?? TOP_N_DEFAULT);
    const w = normalizeWeights(weights);
    const budgetMax = weights.budgetMax;
    const preferred = new Set(
      (weights.preferredBrands ?? []).map((b) => b.trim().toLowerCase()),
    );

    return candidates
      .filter((v) => v.price > 0 && v.price <= budgetMax * (1 + BUDGET_OVERRUN_TOLERANCE))
      .map((v) => this.scoreVariant(v, w, budgetMax, preferred))
      .sort((a, b) => b.matchScore - a.matchScore)
      .slice(0, topN);
  }

  private scoreVariant(
    v: VariantCandidate,
    w: NormalizedWeights,
    budgetMax: number,
    preferred: ReadonlySet<string>,
  ): RankedMatch {
    const sub: SubScores = {
      cpu: scoreCpu(v),
      gpu: scoreGpu(v),
      display: scoreDisplay(v),
      portability: scorePortability(v),
      battery: scoreBattery(v),
      memory: lerpNorm(v.ramGb, 8, RAM_CEILING_GB),
      storage: lerpNorm(v.storageGb, 256, STORAGE_CEILING_GB),
      budgetFit: scoreBudgetFit(v.price, budgetMax),
    };

    const raw =
      sub.cpu * w.cpu +
      sub.gpu * w.gpu +
      sub.display * w.display +
      sub.portability * w.portability +
      sub.battery * w.battery +
      sub.memory * w.memory +
      sub.storage * w.storage +
      sub.budgetFit * w.budget;

    const brandMatched = preferred.has(v.brand.trim().toLowerCase());
    const brandBonus = brandMatched ? BRAND_BONUS * 0.05 : 0;
    const matchScore = round1(clamp01(raw + brandBonus) * 100);

    const matchReasons = buildContributions(v, sub, w, budgetMax, brandMatched)
      .slice(0, REASONS_COUNT)
      .map((c) => ({ code: c.code, text: c.text }));

    return {
      variantId: v.id,
      sku: v.sku,
      brand: v.brand,
      matchScore,
      matchReasons,
      breakdown: sub,
    };
  }
}
