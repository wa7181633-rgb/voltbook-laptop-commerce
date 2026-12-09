class LaptopVariant {
  final String id;
  final String sku;
  final String colorName;
  final int colorHex;
  final String cpu;
  final String gpu;
  final int ramGb;
  final int storageGb;
  final double displayIn;
  final int displayHz;
  final String panelType;
  final double weightKg;
  final int batteryWh;
  final double price;
  final int stock;

  const LaptopVariant({
    required this.id,
    required this.sku,
    this.colorName = 'Obsidian Black',
    this.colorHex = 0xFF1E293B,
    required this.cpu,
    required this.gpu,
    required this.ramGb,
    required this.storageGb,
    required this.displayIn,
    required this.displayHz,
    required this.panelType,
    required this.weightKg,
    required this.batteryWh,
    required this.price,
    this.stock = 12,
  });

  factory LaptopVariant.fromJson(Map<String, dynamic> json) => LaptopVariant(
        id: json['id'] as String,
        sku: json['sku'] as String,
        colorName: (json['color'] as String?) ?? 'Obsidian Black',
        cpu: json['cpu'] as String,
        gpu: json['gpu'] as String,
        ramGb: (json['ramGb'] as num).toInt(),
        storageGb: (json['storageGb'] as num).toInt(),
        displayIn: (json['displayIn'] as num).toDouble(),
        displayHz: (json['displayHz'] as num).toInt(),
        panelType: json['panelType'] as String,
        weightKg: (json['weightKg'] as num).toDouble(),
        batteryWh: (json['batteryWh'] as num).toInt(),
        price: (json['price'] as num).toDouble(),
        stock: (json['stock'] as num?)?.toInt() ?? 10,
      );
}

class LaptopItem {
  final String id;
  final String brand;
  final String model;
  final String category;
  final String badge;
  final String tagline;
  final String description;
  final double rating;
  final int reviews;
  final String imageUrl;
  final List<LaptopVariant> variants;

  const LaptopItem({
    required this.id,
    required this.brand,
    required this.model,
    required this.category,
    required this.badge,
    required this.tagline,
    required this.description,
    required this.rating,
    required this.reviews,
    required this.imageUrl,
    required this.variants,
  });

  factory LaptopItem.fromJson(Map<String, dynamic> json) {
    final images = (json['images'] as List<dynamic>?) ?? const [];
    final variantsRaw = (json['variants'] as List<dynamic>?) ?? const [];
    return LaptopItem(
      id: json['id'] as String,
      brand: json['brand'] as String,
      model: json['model'] as String,
      category: json['category'] as String,
      badge: (json['category'] as String).toUpperCase(),
      tagline: (json['tagline'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      rating: 4.8,
      reviews: 120,
      imageUrl: images.isNotEmpty
          ? images.first as String
          : 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=900',
      variants: variantsRaw
          .map((v) => LaptopVariant.fromJson(v as Map<String, dynamic>))
          .toList(),
    );
  }
}

const kInitialLaptops = <LaptopItem>[
  LaptopItem(
    id: 'lap-g16',
    brand: 'ASUS',
    model: 'ROG Zephyrus G16 OLED',
    category: 'gaming',
    badge: '240Hz OLED',
    tagline: 'Ultra-thin CNC aluminum powerhouse with RTX 5070',
    description: 'Precision CNC-milled gaming ultrabook featuring a 240Hz Nebula OLED panel, tri-fan vapor chamber cooling, and Dolby Atmos 6-speaker audio.',
    rating: 4.9,
    reviews: 184,
    imageUrl: 'https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=900',
    variants: [
      LaptopVariant(id: 'v-g16-1', sku: 'ASUS-G16-16-5060', colorName: 'Eclipse Gray', colorHex: 0xFF334155, cpu: 'Intel Core Ultra 9 285H', gpu: 'NVIDIA RTX 5060 8GB', ramGb: 16, storageGb: 1024, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 1.85, batteryWh: 90, price: 1899, stock: 14),
      LaptopVariant(id: 'v-g16-2', sku: 'ASUS-G16-32-5070', colorName: 'Platinum White', colorHex: 0xFFE2E8F0, cpu: 'Intel Core Ultra 9 285H', gpu: 'NVIDIA RTX 5070 12GB', ramGb: 32, storageGb: 2048, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 1.85, batteryWh: 90, price: 2399, stock: 8),
    ],
  ),
  LaptopItem(
    id: 'lap-mbp14',
    brand: 'Apple',
    model: 'MacBook Pro 14 M4 Pro',
    category: 'creator',
    badge: 'STUDIO PRO',
    tagline: 'Liquid Retina XDR Mini-LED · 20-hour endurance',
    description: 'Built for 8K ProRes editing, mobile engineering, and local AI workloads with unified memory bandwidth and whisper-quiet thermals.',
    rating: 4.9,
    reviews: 312,
    imageUrl: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=900',
    variants: [
      LaptopVariant(id: 'v-mbp-1', sku: 'APL-MBP14-24-1TB', colorName: 'Space Black', colorHex: 0xFF18181B, cpu: 'Apple M4 Pro', gpu: 'M4 Pro 16-Core GPU', ramGb: 24, storageGb: 1024, displayIn: 14.2, displayHz: 120, panelType: 'Mini-LED', weightKg: 1.55, batteryWh: 72, price: 1999, stock: 18),
      LaptopVariant(id: 'v-mbp-2', sku: 'APL-MBP14-48-2TB', colorName: 'Silver', colorHex: 0xFFCBD5E1, cpu: 'Apple M4 Max', gpu: 'M4 Max 40-Core GPU', ramGb: 48, storageGb: 2048, displayIn: 14.2, displayHz: 120, panelType: 'Mini-LED', weightKg: 1.62, batteryWh: 72, price: 3199, stock: 5),
    ],
  ),
  LaptopItem(
    id: 'lap-x1c',
    brand: 'Lenovo',
    model: 'ThinkPad X1 Carbon G13',
    category: 'ultrabook',
    badge: '0.98KG CARBON',
    tagline: 'Sub-1kg aerospace carbon fiber executive flagship',
    description: 'Featherweight 0.98kg chassis engineered for executives and founders — 120Hz OLED display, iconic tactile keyboard, and MIL-STD durability.',
    rating: 4.8,
    reviews: 129,
    imageUrl: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=900',
    variants: [
      LaptopVariant(id: 'v-x1c-1', sku: 'LEN-X1C13-16-512', colorName: 'Carbon Black', colorHex: 0xFF0F172A, cpu: 'Intel Core Ultra 7 258V', gpu: 'Intel Arc 140V', ramGb: 16, storageGb: 512, displayIn: 14.0, displayHz: 120, panelType: 'OLED', weightKg: 0.98, batteryWh: 57, price: 1599, stock: 22),
      LaptopVariant(id: 'v-x1c-2', sku: 'LEN-X1C13-32-1TB', colorName: 'Carbon Black', colorHex: 0xFF0F172A, cpu: 'Intel Core Ultra 7 258V', gpu: 'Intel Arc 140V', ramGb: 32, storageGb: 1024, displayIn: 14.0, displayHz: 120, panelType: 'OLED', weightKg: 0.98, batteryWh: 57, price: 1899, stock: 11),
    ],
  ),
  LaptopItem(
    id: 'lap-legion',
    brand: 'Lenovo',
    model: 'Legion Pro 7i Gen 10',
    category: 'gaming',
    badge: 'RTX 5080 BEAST',
    tagline: 'Full-wattage 175W RTX 5080 · ColdFront Hyper',
    description: 'Desktop-replacement graphics horsepower built for 4K ray-traced gaming, Unreal Engine 5, and running local LLMs.',
    rating: 4.9,
    reviews: 204,
    imageUrl: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=900',
    variants: [
      LaptopVariant(id: 'v-leg-1', sku: 'LEN-LP7-32-5080', colorName: 'Eclipse Black', colorHex: 0xFF111827, cpu: 'Intel Core Ultra 9 275HX', gpu: 'NVIDIA RTX 5080 16GB', ramGb: 32, storageGb: 2048, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 2.55, batteryWh: 99, price: 2699, stock: 7),
      LaptopVariant(id: 'v-leg-2', sku: 'LEN-LP7-64-5090', colorName: 'Eclipse Black', colorHex: 0xFF111827, cpu: 'Intel Core Ultra 9 275HX', gpu: 'NVIDIA RTX 5090 24GB', ramGb: 64, storageGb: 4096, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 2.62, batteryWh: 99, price: 3799, stock: 3),
    ],
  ),
  LaptopItem(
    id: 'lap-xps14',
    brand: 'Dell',
    model: 'XPS 14 Creator OLED',
    category: 'creator',
    badge: 'INFINITY OLED',
    tagline: 'CNC aluminum & Gorilla Glass with discrete RTX',
    description: 'Borderless InfinityEdge OLED screen paired with RTX studio acceleration for architects, video editors, and full-stack developers.',
    rating: 4.7,
    reviews: 97,
    imageUrl: 'https://images.unsplash.com/photo-1588872657578-7efd1f1555ed?w=900',
    variants: [
      LaptopVariant(id: 'v-xps-1', sku: 'DEL-XPS14-16-4050', colorName: 'Platinum', colorHex: 0xFFD1D5DB, cpu: 'Intel Core Ultra 7 255H', gpu: 'NVIDIA RTX 4050 6GB', ramGb: 16, storageGb: 1024, displayIn: 14.5, displayHz: 120, panelType: 'OLED', weightKg: 1.68, batteryWh: 70, price: 1499, stock: 15),
      LaptopVariant(id: 'v-xps-2', sku: 'DEL-XPS14-32-4060', colorName: 'Graphite', colorHex: 0xFF374151, cpu: 'Intel Core Ultra 9 285H', gpu: 'NVIDIA RTX 4060 8GB', ramGb: 32, storageGb: 2048, displayIn: 14.5, displayHz: 120, panelType: 'OLED', weightKg: 1.72, batteryWh: 70, price: 1949, stock: 9),
    ],
  ),
  LaptopItem(
    id: 'lap-swift14',
    brand: 'Acer',
    model: 'Swift 14 AI',
    category: 'ultrabook',
    badge: 'BEST VALUE',
    tagline: 'Ryzen AI 9 · 1.26kg · 16-Hour Battery',
    description: 'Best-value coding and university ultrabook in Pakistan — crisp 120Hz display, all-day battery life, and fast Ryzen AI NPU.',
    rating: 4.7,
    reviews: 156,
    imageUrl: 'https://images.unsplash.com/photo-1525547719571-a2d4ac8945e2?w=900',
    variants: [
      LaptopVariant(id: 'v-sw-1', sku: 'ACR-SW14-16-1TB', colorName: 'Steam Blue', colorHex: 0xFF3B82F6, cpu: 'AMD Ryzen AI 9 365', gpu: 'AMD Radeon 880M', ramGb: 16, storageGb: 1024, displayIn: 14.0, displayHz: 120, panelType: 'IPS', weightKg: 1.26, batteryWh: 75, price: 1049, stock: 26),
      LaptopVariant(id: 'v-sw-2', sku: 'ACR-SW14-32-1TB', colorName: 'Steam Blue', colorHex: 0xFF3B82F6, cpu: 'AMD Ryzen AI 9 HX 370', gpu: 'AMD Radeon 890M', ramGb: 32, storageGb: 1024, displayIn: 14.0, displayHz: 120, panelType: 'OLED', weightKg: 1.28, batteryWh: 75, price: 1299, stock: 12),
    ],
  ),
];
