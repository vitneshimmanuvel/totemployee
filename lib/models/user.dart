class AppUser {
  final String id;
  final String phone;
  final String name;
  final String? email;

  AppUser({
    required this.id,
    required this.phone,
    required this.name,
    this.email,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id']?.toString() ?? '',
      phone: json['phone'] ?? '',
      name: json['name'] ?? 'Customer',
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'phone': phone,
    'name': name,
    'email': email,
  };
}

class Order {
  final String id;
  final String orderNumber;
  final String status;
  final double totalAmount;
  final String createdAt;
  final List<OrderItem> items;
  final String? deliveryAddress;
  final String? customerName;
  final String? customerPhone;
  final String? paymentType;

  Order({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.totalAmount,
    required this.createdAt,
    required this.items,
    this.deliveryAddress,
    this.customerName,
    this.customerPhone,
    this.paymentType,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    // Handle nested customerLocation from active orders API
    final location = json['customerLocation'] as Map<String, dynamic>?;

    return Order(
      id: json['id']?.toString() ?? '',
      orderNumber: json['orderNumber'] ?? json['order_number'] ?? '',
      status: json['status'] ?? 'pending',
      totalAmount: double.tryParse(json['totalAmount']?.toString() ?? json['total_amount']?.toString() ?? '0') ?? 0,
      createdAt: json['createdAt'] ?? json['created_at'] ?? '',
      items: (json['items'] as List<dynamic>?)
          ?.map((i) => OrderItem.fromJson(i as Map<String, dynamic>))
          .toList() ?? [],
      deliveryAddress: location?['address'] ?? json['deliveryAddress'] ?? json['delivery_address'],
      customerName: json['customerName'] ?? json['customer_name'],
      customerPhone: json['customerPhone'] ?? json['customer_phone'],
      paymentType: json['paymentType'] ?? json['payment_type'],
    );
  }

  String get statusDisplay {
    switch (status) {
      case 'pending': return 'Pending';
      case 'accepted': return 'Accepted';
      case 'preparing': return 'Preparing';
      case 'on_the_way': return 'On the Way';
      case 'delivered': return 'Delivered';
      case 'cancelled': return 'Cancelled';
      default: return status;
    }
  }
}

class OrderItem {
  final String name;
  final int quantity;
  final double price;

  OrderItem({required this.name, required this.quantity, required this.price});

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
    );
  }
}
