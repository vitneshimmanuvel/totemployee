class MenuItem {
  final String id;
  final String name;
  final String category;
  final double price;
  final String image;
  final String description;
  final bool available;

  MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.image,
    this.description = '',
    this.available = true,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      image: json['image'] ?? 'https://images.unsplash.com/photo-1597318130878-a3daa3f3421c?w=400',
      description: json['description'] ?? '',
      available: json['status'] == 'Available' || json['is_available'] == true,
    );
  }
}

class CartItem {
  final MenuItem item;
  int quantity;

  CartItem({required this.item, this.quantity = 1});

  double get total => item.price * quantity;
}
