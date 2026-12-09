export interface Variant {
  id: string;
  sku: string;
  color: string;
  cpu: string;
  cpuCores: number;
  gpu: string;
  ramGb: number;
  storageGb: number;
  displayIn: number;
  displayHz: number;
  panelType: 'OLED' | 'Mini-LED' | 'IPS';
  weightKg: number;
  batteryWh: number;
  price: number;
  stock: number;
}

export interface Laptop {
  id: string;
  slug: string;
  brand: string;
  model: string;
  tagline: string;
  description: string;
  image: string;
  category: 'gaming' | 'ultrabook' | 'creator' | 'workstation';
  rating: number;
  reviews: number;
  variants: Variant[];
}

export const INITIAL_CATALOG: Laptop[] = [
  {
    id: 'lap-g16',
    slug: 'asus-rog-zephyrus-g16-2026',
    brand: 'ASUS',
    model: 'ROG Zephyrus G16 OLED',
    tagline: 'Ultra-thin 240Hz OLED powerhouse with RTX 5070',
    description: 'CNC-milled aluminum gaming ultrabook pairing a 240Hz Nebula OLED display with vapor-chamber cooling.',
    image: 'https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=900',
    category: 'gaming',
    rating: 4.9,
    reviews: 184,
    variants: [
      { id: 'v-g16-1', sku: 'ASUS-G16-16-5060', color: 'Eclipse Gray', cpu: 'Intel Core Ultra 9 285H', cpuCores: 16, gpu: 'NVIDIA RTX 5060 8GB', ramGb: 16, storageGb: 1024, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 1.85, batteryWh: 90, price: 1899, stock: 14 },
      { id: 'v-g16-2', sku: 'ASUS-G16-32-5070', color: 'Platinum White', cpu: 'Intel Core Ultra 9 285H', cpuCores: 16, gpu: 'NVIDIA RTX 5070 12GB', ramGb: 32, storageGb: 2048, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 1.85, batteryWh: 90, price: 2399, stock: 8 },
    ],
  },
  {
    id: 'lap-mbp14',
    slug: 'apple-macbook-pro-14-m4-pro',
    brand: 'Apple',
    model: 'MacBook Pro 14 M4 Pro',
    tagline: 'Reference Mini-LED studio performance & 20h battery',
    description: 'Liquid Retina XDR Mini-LED display, high-bandwidth unified memory, and silent thermal efficiency.',
    image: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=900',
    category: 'creator',
    rating: 4.9,
    reviews: 312,
    variants: [
      { id: 'v-mbp-1', sku: 'APL-MBP14-24-1TB', color: 'Space Black', cpu: 'Apple M4 Pro', cpuCores: 12, gpu: 'Apple M4 Pro 16-Core GPU', ramGb: 24, storageGb: 1024, displayIn: 14.2, displayHz: 120, panelType: 'Mini-LED', weightKg: 1.55, batteryWh: 72, price: 1999, stock: 18 },
      { id: 'v-mbp-2', sku: 'APL-MBP14-48-2TB', color: 'Silver', cpu: 'Apple M4 Max', cpuCores: 16, gpu: 'Apple M4 Max 40-Core GPU', ramGb: 48, storageGb: 2048, displayIn: 14.2, displayHz: 120, panelType: 'Mini-LED', weightKg: 1.62, batteryWh: 72, price: 3199, stock: 5 },
    ],
  },
  {
    id: 'lap-x1c',
    slug: 'lenovo-thinkpad-x1-carbon-g13',
    brand: 'Lenovo',
    model: 'ThinkPad X1 Carbon Gen 13',
    tagline: 'Sub-1kg carbon fiber executive flagship',
    description: 'Featherweight 0.98kg chassis with 120Hz OLED display, legendary keyboard, and enterprise security.',
    image: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=900',
    category: 'ultrabook',
    rating: 4.8,
    reviews: 129,
    variants: [
      { id: 'v-x1c-1', sku: 'LEN-X1C13-16-512', color: 'Carbon Black', cpu: 'Intel Core Ultra 7 258V', cpuCores: 8, gpu: 'Intel Arc 140V Integrated', ramGb: 16, storageGb: 512, displayIn: 14.0, displayHz: 120, panelType: 'OLED', weightKg: 0.98, batteryWh: 57, price: 1599, stock: 22 },
      { id: 'v-x1c-2', sku: 'LEN-X1C13-32-1TB', color: 'Carbon Black', cpu: 'Intel Core Ultra 7 258V', cpuCores: 8, gpu: 'Intel Arc 140V Integrated', ramGb: 32, storageGb: 1024, displayIn: 14.0, displayHz: 120, panelType: 'OLED', weightKg: 0.98, batteryWh: 57, price: 1899, stock: 11 },
    ],
  },
  {
    id: 'lap-legion',
    slug: 'lenovo-legion-pro-7i-2026',
    brand: 'Lenovo',
    model: 'Legion Pro 7i Gen 10',
    tagline: 'Desktop-class RTX 5080 / 5090 thermal monster',
    description: 'Full-wattage 175W RTX graphics, ColdFront Hyper cooling, and 240Hz OLED for esports & local LLMs.',
    image: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=900',
    category: 'gaming',
    rating: 4.9,
    reviews: 204,
    variants: [
      { id: 'v-leg-1', sku: 'LEN-LP7-32-5080', color: 'Eclipse Black', cpu: 'Intel Core Ultra 9 275HX', cpuCores: 24, gpu: 'NVIDIA RTX 5080 16GB', ramGb: 32, storageGb: 2048, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 2.55, batteryWh: 99, price: 2699, stock: 7 },
      { id: 'v-leg-2', sku: 'LEN-LP7-64-5090', color: 'Eclipse Black', cpu: 'Intel Core Ultra 9 275HX', cpuCores: 24, gpu: 'NVIDIA RTX 5090 24GB', ramGb: 64, storageGb: 4096, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 2.62, batteryWh: 99, price: 3799, stock: 3 },
    ],
  },
  {
    id: 'lap-xps14',
    slug: 'dell-xps-14-oled',
    brand: 'Dell',
    model: 'XPS 14 Creator Edition',
    tagline: 'InfinityEdge OLED & discrete RTX graphics',
    description: 'CNC machined aluminum & Gorilla Glass Victus tailored for video editors, architects, and engineers.',
    image: 'https://images.unsplash.com/photo-1588872657578-7efd1f1555ed?w=900',
    category: 'creator',
    rating: 4.7,
    reviews: 97,
    variants: [
      { id: 'v-xps-1', sku: 'DEL-XPS14-16-4050', color: 'Platinum', cpu: 'Intel Core Ultra 7 255H', cpuCores: 16, gpu: 'NVIDIA RTX 4050 6GB', ramGb: 16, storageGb: 1024, displayIn: 14.5, displayHz: 120, panelType: 'OLED', weightKg: 1.68, batteryWh: 70, price: 1499, stock: 15 },
      { id: 'v-xps-2', sku: 'DEL-XPS14-32-4060', color: 'Graphite', cpu: 'Intel Core Ultra 9 285H', cpuCores: 16, gpu: 'NVIDIA RTX 4060 8GB', ramGb: 32, storageGb: 2048, displayIn: 14.5, displayHz: 120, panelType: 'OLED', weightKg: 1.72, batteryWh: 70, price: 1949, stock: 9 },
    ],
  },
  {
    id: 'lap-swift14',
    slug: 'acer-swift-14-ai',
    brand: 'Acer',
    model: 'Swift 14 AI',
    tagline: 'High-value Ryzen AI 9 ultrabook under $1,100',
    description: 'Everyday coding and productivity champion with 12-core Ryzen AI 9 efficiency and 16-hour battery.',
    image: 'https://images.unsplash.com/photo-1525547719571-a2d4ac8945e2?w=900',
    category: 'ultrabook',
    rating: 4.7,
    reviews: 156,
    variants: [
      { id: 'v-sw-1', sku: 'ACR-SW14-16-1TB', color: 'Steam Blue', cpu: 'AMD Ryzen AI 9 365', cpuCores: 10, gpu: 'AMD Radeon 880M Integrated', ramGb: 16, storageGb: 1024, displayIn: 14.0, displayHz: 120, panelType: 'IPS', weightKg: 1.26, batteryWh: 75, price: 1049, stock: 26 },
      { id: 'v-sw-2', sku: 'ACR-SW14-32-1TB', color: 'Steam Blue', cpu: 'AMD Ryzen AI 9 HX 370', cpuCores: 12, gpu: 'AMD Radeon 890M Integrated', ramGb: 32, storageGb: 1024, displayIn: 14.0, displayHz: 120, panelType: 'OLED', weightKg: 1.28, batteryWh: 75, price: 1299, stock: 12 },
    ],
  },
];
