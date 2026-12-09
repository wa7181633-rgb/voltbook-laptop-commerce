import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main(): Promise<void> {
  const adminPassword = await bcrypt.hash('AdminVolt2026!', 10);
  await prisma.user.upsert({
    where: { email: 'admin@voltbook.dev' },
    update: {},
    create: {
      email: 'admin@voltbook.dev',
      name: 'VoltBook Admin',
      password: adminPassword,
      role: 'ADMIN',
    },
  });

  await prisma.promoCode.upsert({
    where: { code: 'VOLT10' },
    update: {},
    create: { code: 'VOLT10', type: 'PERCENT', value: 10, minSpend: 500, maxUses: 1000 },
  });

  await prisma.promoCode.upsert({
    where: { code: 'PRO200' },
    update: {},
    create: { code: 'PRO200', type: 'FIXED', value: 200, minSpend: 1500, maxUses: 500 },
  });

  const catalog = [
    {
      slug: 'asus-rog-zephyrus-g16-2026',
      brand: 'ASUS',
      model: 'ROG Zephyrus G16 OLED',
      tagline: 'Ultra-thin 240Hz OLED powerhouse with RTX 5070',
      description: 'CNC-milled aluminum gaming ultrabook pairing a 240Hz Nebula OLED display with vapor-chamber cooling.',
      imagesJson: JSON.stringify(['https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=900']),
      basePrice: 1899,
      category: 'gaming',
      variants: [
        { sku: 'ASUS-G16-16-5060', color: 'Eclipse Gray', cpu: 'Intel Core Ultra 9 285H', cpuCores: 16, gpu: 'NVIDIA RTX 5060 8GB', ramGb: 16, storageGb: 1024, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 1.85, batteryWh: 90, price: 1899, stock: 14 },
        { sku: 'ASUS-G16-32-5070', color: 'Platinum White', cpu: 'Intel Core Ultra 9 285H', cpuCores: 16, gpu: 'NVIDIA RTX 5070 12GB', ramGb: 32, storageGb: 2048, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 1.85, batteryWh: 90, price: 2399, stock: 8 },
      ],
    },
    {
      slug: 'apple-macbook-pro-14-m4-pro',
      brand: 'Apple',
      model: 'MacBook Pro 14 M4 Pro',
      tagline: 'Reference Mini-LED studio performance with all-day battery',
      description: 'Liquid Retina XDR Mini-LED display, silent unified memory bandwidth, and 20-hour real-world endurance.',
      imagesJson: JSON.stringify(['https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=900']),
      basePrice: 1999,
      category: 'creator',
      variants: [
        { sku: 'APL-MBP14-24-1TB', color: 'Space Black', cpu: 'Apple M4 Pro', cpuCores: 12, gpu: 'Apple M4 Pro 16-Core GPU', ramGb: 24, storageGb: 1024, displayIn: 14.2, displayHz: 120, panelType: 'Mini-LED', weightKg: 1.55, batteryWh: 72, price: 1999, stock: 18 },
        { sku: 'APL-MBP14-48-2TB', color: 'Silver', cpu: 'Apple M4 Max', cpuCores: 16, gpu: 'Apple M4 Max 40-Core GPU', ramGb: 48, storageGb: 2048, displayIn: 14.2, displayHz: 120, panelType: 'Mini-LED', weightKg: 1.62, batteryWh: 72, price: 3199, stock: 5 },
      ],
    },
    {
      slug: 'lenovo-thinkpad-x1-carbon-g13',
      brand: 'Lenovo',
      model: 'ThinkPad X1 Carbon Gen 13',
      tagline: 'Sub-1kg carbon fiber executive flagship',
      description: 'Featherweight 0.98kg Aura Edition chassis with 120Hz OLED display, legendary keyboard, and MIL-STD durability.',
      imagesJson: JSON.stringify(['https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=900']),
      basePrice: 1599,
      category: 'ultrabook',
      variants: [
        { sku: 'LEN-X1C13-16-512', color: 'Carbon Black', cpu: 'Intel Core Ultra 7 258V', cpuCores: 8, gpu: 'Intel Arc 140V Integrated', ramGb: 16, storageGb: 512, displayIn: 14.0, displayHz: 120, panelType: 'OLED', weightKg: 0.98, batteryWh: 57, price: 1599, stock: 22 },
        { sku: 'LEN-X1C13-32-1TB', color: 'Carbon Black', cpu: 'Intel Core Ultra 7 258V', cpuCores: 8, gpu: 'Intel Arc 140V Integrated', ramGb: 32, storageGb: 1024, displayIn: 14.0, displayHz: 120, panelType: 'OLED', weightKg: 0.98, batteryWh: 57, price: 1899, stock: 11 },
      ],
    },
    {
      slug: 'lenovo-legion-pro-7i-2026',
      brand: 'Lenovo',
      model: 'Legion Pro 7i Gen 10',
      tagline: 'Desktop-class RTX 5080 thermal monster',
      description: 'Full-wattage 175W RTX 5080 graphics, ColdFront Hyper thermal array, and 240Hz HDR display built for competitive gaming and local LLM inference.',
      imagesJson: JSON.stringify(['https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=900']),
      basePrice: 2699,
      category: 'gaming',
      variants: [
        { sku: 'LEN-LP7-32-5080', color: 'Eclipse Black', cpu: 'Intel Core Ultra 9 275HX', cpuCores: 24, gpu: 'NVIDIA RTX 5080 16GB', ramGb: 32, storageGb: 2048, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 2.55, batteryWh: 99, price: 2699, stock: 7 },
        { sku: 'LEN-LP7-64-5090', color: 'Eclipse Black', cpu: 'Intel Core Ultra 9 275HX', cpuCores: 24, gpu: 'NVIDIA RTX 5090 24GB', ramGb: 64, storageGb: 4096, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 2.62, batteryWh: 99, price: 3799, stock: 3 },
      ],
    },
    {
      slug: 'dell-xps-14-oled',
      brand: 'Dell',
      model: 'XPS 14 Creator Edition',
      tagline: 'Edge-to-edge InfinityEdge OLED & discrete RTX power',
      description: 'CNC machined aluminum & Gorilla Glass Victus design tailored for video editors, architects, and mobile engineers.',
      imagesJson: JSON.stringify(['https://images.unsplash.com/photo-1588872657578-7efd1f1555ed?w=900']),
      basePrice: 1499,
      category: 'creator',
      variants: [
        { sku: 'DEL-XPS14-16-4050', color: 'Platinum', cpu: 'Intel Core Ultra 7 255H', cpuCores: 16, gpu: 'NVIDIA RTX 4050 6GB', ramGb: 16, storageGb: 1024, displayIn: 14.5, displayHz: 120, panelType: 'OLED', weightKg: 1.68, batteryWh: 70, price: 1499, stock: 15 },
        { sku: 'DEL-XPS14-32-4060', color: 'Graphite', cpu: 'Intel Core Ultra 9 285H', cpuCores: 16, gpu: 'NVIDIA RTX 4060 8GB', ramGb: 32, storageGb: 2048, displayIn: 14.5, displayHz: 120, panelType: 'OLED', weightKg: 1.72, batteryWh: 70, price: 1949, stock: 9 },
      ],
    },
    {
      slug: 'acer-swift-14-ai',
      brand: 'Acer',
      model: 'Swift 14 AI',
      tagline: 'High-value Ryzen AI 9 ultrabook under $1,100',
      description: 'Everyday coding and productivity champion with 12-core Ryzen AI 9 efficiency, 1.26kg chassis, and 16-hour battery.',
      imagesJson: JSON.stringify(['https://images.unsplash.com/photo-1525547719571-a2d4ac8945e2?w=900']),
      basePrice: 1049,
      category: 'ultrabook',
      variants: [
        { sku: 'ACR-SW14-16-1TB', color: 'Steam Blue', cpu: 'AMD Ryzen AI 9 365', cpuCores: 10, gpu: 'AMD Radeon 880M Integrated', ramGb: 16, storageGb: 1024, displayIn: 14.0, displayHz: 120, panelType: 'IPS', weightKg: 1.26, batteryWh: 75, price: 1049, stock: 26 },
        { sku: 'ACR-SW14-32-1TB', color: 'Steam Blue', cpu: 'AMD Ryzen AI 9 HX 370', cpuCores: 12, gpu: 'AMD Radeon 890M Integrated', ramGb: 32, storageGb: 1024, displayIn: 14.0, displayHz: 120, panelType: 'OLED', weightKg: 1.28, batteryWh: 75, price: 1299, stock: 12 },
      ],
    },
  ];

  for (const item of catalog) {
    const { variants, ...laptopData } = item;
    await prisma.laptop.upsert({
      where: { slug: laptopData.slug },
      update: {},
      create: {
        ...laptopData,
        variants: {
          create: variants,
        },
      },
    });
  }

  console.log('Seeded VoltBook catalog, promo codes, and admin user.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
