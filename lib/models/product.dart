class Product {
  final String id, category, name, imageUrl, description;
  final double price;
  final bool isAvailable, featured;
  final int sortOrder;
  const Product({required this.id, required this.category, required this.name,
    required this.price, required this.imageUrl, required this.isAvailable,
    required this.description, this.featured = false, this.sortOrder = 999999});

  factory Product.fromMap(Map<String, dynamic> m) {
    bool flag(dynamic v, bool fallback) {
      final s = (v ?? '').toString().trim().toLowerCase();
      if (s.isEmpty) return fallback;
      return ['true', '1', 'yes', 'نعم', 'متاح'].contains(s);
    }
    return Product(
      id: (m['id'] ?? '').toString().trim(),
      category: (m['category'] ?? '').toString().trim(),
      name: (m['name'] ?? '').toString().trim(),
      price: double.tryParse((m['price'] ?? '0').toString().replaceAll(',', '').trim()) ?? 0,
      imageUrl: (m['imageUrl'] ?? '').toString().trim(),
      isAvailable: flag(m['isAvailable'], true),
      description: (m['description'] ?? '').toString().trim(),
      featured: flag(m['featured'], false),
      sortOrder: int.tryParse((m['sortOrder'] ?? '').toString()) ?? 999999,
    );
  }
}
