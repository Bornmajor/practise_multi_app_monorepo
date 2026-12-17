/// Shared because catalog (customer), checkout (customer) and order details
/// (courier/admin) all show products.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.priceCents,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    name: json['name'] as String,
    priceCents: json['priceCents'] as int,
  );

  final String id;
  final String name;

  /// Money as integer cents – never use double for money.
  final int priceCents;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'priceCents': priceCents,
  };

  @override
  bool operator ==(Object other) =>
      other is Product &&
      other.id == id &&
      other.name == name &&
      other.priceCents == priceCents;

  @override
  int get hashCode => Object.hash(id, name, priceCents);
}
