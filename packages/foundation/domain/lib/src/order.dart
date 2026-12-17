enum OrderStatus { placed, preparing, pickedUp, delivered, cancelled }

/// One line of an order. Name and price are COPIED at order time, so later
/// price changes in the catalog don't rewrite old orders.
class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.unitPriceCents,
    required this.quantity,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'] as String,
    name: json['name'] as String,
    unitPriceCents: json['unitPriceCents'] as int,
    quantity: json['quantity'] as int,
  );

  final String productId;
  final String name;
  final int unitPriceCents;
  final int quantity;

  int get totalCents => unitPriceCents * quantity;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'unitPriceCents': unitPriceCents,
    'quantity': quantity,
  };
}

class Order {
  const Order({
    required this.id,
    required this.customerId,
    required this.items,
    required this.status,
    this.courierId,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    customerId: json['customerId'] as String,
    courierId: json['courierId'] as String?,
    status: OrderStatus.values.byName(json['status'] as String),
    items: (json['items'] as List)
        .cast<Map<String, dynamic>>()
        .map(OrderItem.fromJson)
        .toList(),
  );

  final String id;
  final String customerId;

  /// Null until a courier accepts the job.
  final String? courierId;
  final OrderStatus status;
  final List<OrderItem> items;

  int get totalCents => items.fold(0, (sum, i) => sum + i.totalCents);

  Order copyWith({OrderStatus? status, String? courierId}) => Order(
    id: id,
    customerId: customerId,
    items: items,
    status: status ?? this.status,
    courierId: courierId ?? this.courierId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'customerId': customerId,
    'courierId': courierId,
    'status': status.name,
    'items': [for (final i in items) i.toJson()],
  };
}
