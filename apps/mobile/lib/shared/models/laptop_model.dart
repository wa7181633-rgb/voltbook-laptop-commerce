class LaptopVariant {
  final String id;
  final String sku;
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

  const LaptopVariant({
    required this.id,
    required this.sku,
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
  });

  factory LaptopVariant.fromJson(Map<String, dynamic> json) => LaptopVariant(
        id: json['id'] as String,
        sku: json['sku'] as String,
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
      );
}

class LaptopItem {
  final String id;
  final String brand;
  final String model;
  final String category;
  final String tagline;
  final String imageUrl;
  final List<LaptopVariant> variants;

  const LaptopItem({
    required this.id,
    required this.brand,
    required this.model,
    required this.category,
    required this.tagline,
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
      tagline: (json['tagline'] as String?) ?? '',
      imageUrl: images.isNotEmpty
          ? images.first as String
          : 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=800',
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
    tagline: '240Hz Nebula OLED · RTX 5070',
    imageUrl: 'https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=800',
    variants: [
      LaptopVariant(id: 'v-g16-1', sku: 'ASUS-G16-16-5060', cpu: 'Intel Core Ultra 9 285H', gpu: 'NVIDIA RTX 5060 8GB', ramGb: 16, storageGb: 1024, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 1.85, batteryWh: 90, price: 1899),
      LaptopVariant(id: 'v-g16-2', sku: 'ASUS-G16-32-5070', cpu: 'Intel Core Ultra 9 285H', gpu: 'NVIDIA RTX 5070 12GB', ramGb: 32, storageGb: 2048, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 1.85, batteryWh: 90, price: 2399),
    ],
  ),
  LaptopItem(
    id: 'lap-mbp14',
    brand: 'Apple',
    model: 'MacBook Pro 14 M4 Pro',
    category: 'creator',
    tagline: 'Mini-LED XDR · 20h battery',
    imageUrl: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=800',
    variants: [
      LaptopVariant(id: 'v-mbp-1', sku: 'APL-MBP14-24-1TB', cpu: 'Apple M4 Pro', gpu: 'M4 Pro 16-Core GPU', ramGb: 24, storageGb: 1024, displayIn: 14.2, displayHz: 120, panelType: 'Mini-LED', weightKg: 1.55, batteryWh: 72, price: 1999),
      LaptopVariant(id: 'v-mbp-2', sku: 'APL-MBP14-48-2TB', cpu: 'Apple M4 Max', gpu: 'M4 Max 40-Core GPU', ramGb: 48, storageGb: 2048, displayIn: 14.2, displayHz: 120, panelType: 'Mini-LED', weightKg: 1.62, batteryWh: 72, price: 3199),
    ],
  ),
  LaptopItem(
    id: 'lap-x1c',
    brand: 'Lenovo',
    model: 'ThinkPad X1 Carbon Gen 13',
    category: 'ultrabook',
    tagline: '0.98kg Carbon Fiber · 120Hz OLED',
    imageUrl: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=800',
    variants: [
      LaptopVariant(id: 'v-x1c-1', sku: 'LEN-X1C13-16-512', cpu: 'Intel Core Ultra 7 258V', gpu: 'Intel Arc 140V', ramGb: 16, storageGb: 512, displayIn: 14.0, displayHz: 120, panelType: 'OLED', weightKg: 0.98, batteryWh: 57, price: 1599),
    ],
  ),
  LaptopItem(
    id: 'lap-legion',
    brand: 'Lenovo',
    model: 'Legion Pro 7i Gen 10',
    category: 'gaming',
    tagline: '175W RTX 5080 · 240Hz OLED',
    imageUrl: 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=800',
    variants: [
      LaptopVariant(id: 'v-leg-1', sku: 'LEN-LP7-32-5080', cpu: 'Intel Core Ultra 9 275HX', gpu: 'NVIDIA RTX 5080 16GB', ramGb: 32, storageGb: 2048, displayIn: 16.0, displayHz: 240, panelType: 'OLED', weightKg: 2.55, batteryWh: 99, price: 2699),
    ],
  ),
  LaptopItem(
    id: 'lap-swift14',
    brand: 'Acer',
    model: 'Swift 14 AI',
    category: 'ultrabook',
    tagline: 'Ryzen AI 9 · 1.26kg · Value Champ',
    imageUrl: 'https://images.unsplash.com/photo-1525547719571-a2d4ac8945e2?w=800',
    variants: [
      LaptopVariant(id: 'v-sw-1', sku: 'ACR-SW14-16-1TB', cpu: 'AMD Ryzen AI 9 365', gpu: 'AMD Radeon 880M', ramGb: 16, storageGb: 1024, displayIn: 14.0, displayHz: 120, panelType: 'IPS', weightKg: 1.26, batteryWh: 75, price: 1049),
    ],
  ),
];
