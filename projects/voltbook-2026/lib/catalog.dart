class Laptop {
  const Laptop(this.id, this.brand, this.name, this.category, this.price, this.cpu, this.gpu, this.ram, this.storage, this.display, this.battery, this.weight, this.image);
  final String id, brand, name, category, cpu, gpu, display, image;
  final int price, ram, storage, battery;
  final double weight;
}

const laptops = <Laptop>[
  Laptop('rog-g16','ASUS','ROG Zephyrus G16','Gaming',649999,'Intel Core Ultra 9','NVIDIA RTX 5070',32,1000,'16 OLED / 240Hz',8,1.85,'https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=1000'),
  Laptop('mac-pro','APPLE','MacBook Pro 14','Creator',729999,'Apple M4 Pro','M4 Pro GPU',24,1000,'14.2 Liquid Retina XDR',18,1.60,'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=1000'),
  Laptop('thinkpad-x1','LENOVO','ThinkPad X1 Carbon','Business',489999,'Intel Core Ultra 7','Intel Arc',32,1000,'14 OLED',14,1.08,'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=1000'),
  Laptop('omen-16','HP','Omen Transcend 16','Gaming',559999,'AMD Ryzen 9','NVIDIA RTX 5060',32,1000,'16 IPS / 165Hz',7,2.15,'https://images.unsplash.com/photo-1593642632823-8f785ba67e45?w=1000'),
  Laptop('xps-14','DELL','XPS 14','Business',579999,'Intel Core Ultra 7','Intel Arc',16,1000,'14.5 OLED Touch',12,1.70,'https://images.unsplash.com/photo-1588872657578-7efd1f1555ed?w=1000'),
];
