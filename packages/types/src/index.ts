import { z } from 'zod';

export const OrderStatusSchema = z.enum([
  'PLACED',
  'PAID',
  'PACKED',
  'SHIPPED',
  'DELIVERED',
  'CANCELLED',
]);
export type OrderStatus = z.infer<typeof OrderStatusSchema>;

export const LaptopCategorySchema = z.enum([
  'gaming',
  'ultrabook',
  'workstation',
  'creator',
  'business',
]);
export type LaptopCategory = z.infer<typeof LaptopCategorySchema>;

export const VariantSchema = z.object({
  id: z.string(),
  laptopId: z.string(),
  sku: z.string(),
  color: z.string(),
  cpu: z.string(),
  cpuCores: z.number().int().positive(),
  gpu: z.string(),
  ramGb: z.number().int().positive(),
  storageGb: z.number().int().positive(),
  storageType: z.string(),
  displayIn: z.number().positive(),
  displayHz: z.number().int().positive(),
  panelType: z.string(),
  weightKg: z.number().positive(),
  batteryWh: z.number().int().positive(),
  price: z.number().positive(),
  stock: z.number().int().nonnegative(),
});
export type VariantDTO = z.infer<typeof VariantSchema>;

export const LaptopSchema = z.object({
  id: z.string(),
  slug: z.string(),
  brand: z.string(),
  model: z.string(),
  tagline: z.string().optional(),
  description: z.string(),
  images: z.array(z.string().url()),
  basePrice: z.number().positive(),
  category: LaptopCategorySchema,
  rating: z.number().min(0).max(5).default(4.8),
  reviewCount: z.number().int().nonnegative().default(0),
  variants: z.array(VariantSchema),
});
export type LaptopDTO = z.infer<typeof LaptopSchema>;

export const RecommenderRequestSchema = z.object({
  budgetMax: z.number().positive().finite(),
  gaming: z.number().int().min(0).max(10),
  portability: z.number().int().min(0).max(10),
  battery: z.number().int().min(0).max(10),
  creator: z.number().int().min(0).max(10),
  preferredBrands: z.array(z.string().min(1)).max(10).optional(),
  topN: z.number().int().min(1).max(20).optional(),
});
export type RecommenderRequest = z.infer<typeof RecommenderRequestSchema>;

export const PromoApplySchema = z.object({
  code: z.string().trim().min(2).max(32),
  subtotal: z.number().nonnegative(),
});

export const CheckoutOrderSchema = z.object({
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
export type CheckoutOrderRequest = z.infer<typeof CheckoutOrderSchema>;
