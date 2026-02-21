class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String category;
  final bool canTrade;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.canTrade = false,
  });
}

// Mock Data
final List<Product> mockProducts = [
  Product(
    id: '1',
    name: 'Vintage Camera',
    description: 'A classic 1970s film camera in great condition.',
    price: 1500,
    imageUrl: 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=500',
    category: 'Electronics',
    canTrade: true,
  ),
  Product(
    id: '2',
    name: 'Old Guitar',
    description: 'Acoustic guitar, slightly used but sounds amazing.',
    price: 2500,
    imageUrl: 'https://images.unsplash.com/photo-1550291652-6ea9114a47b1?w=500',
    category: 'Music',
  ),
  Product(
    id: '3',
    name: 'Retro Lamp',
    description: 'Unique design lamp from the 80s.',
    price: 450,
    imageUrl: 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=500',
    category: 'Home Decor',
    canTrade: true,
  ),
  Product(
    id: '4',
    name: 'Old Books Set',
    description: 'Collection of classic literature.',
    price: 300,
    imageUrl: 'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=500',
    category: 'Books',
  ),
];
