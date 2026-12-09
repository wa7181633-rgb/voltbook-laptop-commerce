import { Laptop, Variant } from '../data/catalog';

export interface AiWeights {
  budgetMax: number;
  gaming: number;
  portability: number;
  battery: number;
  creator: number;
}

export interface AiMatch {
  laptop: Laptop;
  variant: Variant;
  score: number;
  reasons: string[];
}

const clamp01 = (n: number) => Math.max(0, Math.min(1, n));

const gpuTier = (gpu: string) => {
  if (/5090|5080|4090|4080/i.test(gpu)) return 1.0;
  if (/5070|4070|m4 max/i.test(gpu)) return 0.9;
  if (/5060|4060|m4 pro/i.test(gpu)) return 0.75;
  if (/4050|5050/i.test(gpu)) return 0.55;
  if (/890m|880m|140v/i.test(gpu)) return 0.45;
  return 0.25;
};

const cpuTier = (cpu: string) => {
  if (/ultra 9|ryzen ai 9|m4 max/i.test(cpu)) return 1.0;
  if (/ultra 7|m4 pro/i.test(cpu)) return 0.85;
  return 0.65;
};

export function runAiRecommender(catalog: Laptop[], w: AiWeights): AiMatch[] {
  const gpuW = w.gaming * 0.75 + w.creator * 0.25;
  const cpuW = w.gaming * 0.3 + w.creator * 0.6 + 0.5;
  const dispW = w.gaming * 0.4 + w.creator * 0.5;
  const memW = w.gaming * 0.3 + w.creator * 0.5;
  const budgetW = 1.5 + (10 - Math.max(w.gaming, w.portability, w.battery, w.creator)) * 0.15;
  const totalW = gpuW + cpuW + dispW + memW + budgetW + w.portability + w.battery || 1;

  const matches: AiMatch[] = [];
  for (const laptop of catalog) {
    for (const v of laptop.variants) {
      if (v.price > w.budgetMax * 1.1) continue;
      const sGpu = gpuTier(v.gpu);
      const sCpu = cpuTier(v.cpu);
      const sDisp = (v.panelType === 'Mini-LED' ? 1 : v.panelType === 'OLED' ? 0.95 : 0.65) * 0.7 + clamp01((v.displayHz - 60) / 180) * 0.3;
      const sPort = clamp01((3.0 - v.weightKg) / 2.0) * 0.7 + clamp01((18 - v.displayIn) / 5) * 0.3;
      const sBat = clamp01((v.batteryWh - 40) / 60);
      const sMem = clamp01((v.ramGb - 8) / 56);
      const sBudget = v.price <= w.budgetMax ? 0.95 : 0.65;

      const raw =
        (sGpu * gpuW +
          sCpu * cpuW +
          sDisp * dispW +
          sPort * w.portability +
          sBat * w.battery +
          sMem * memW +
          sBudget * budgetW) /
        totalW;

      const reasons = [
        `${v.gpu} + ${v.cpu} (${v.ramGb}GB RAM)`,
        `${v.displayIn}" ${v.displayHz}Hz ${v.panelType} · ${v.weightKg}kg`,
        `$${v.price.toLocaleString()} (${v.price <= w.budgetMax ? `$${(w.budgetMax - v.price).toLocaleString()} under budget` : 'within 10% flex'})`,
      ];

      matches.push({ laptop, variant: v, score: Math.round(clamp01(raw) * 1000) / 10, reasons });
    }
  }
  return matches.sort((a, b) => b.score - a.score).slice(0, 4);
}
