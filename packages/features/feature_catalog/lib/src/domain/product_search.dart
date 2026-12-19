import 'package:domain/domain.dart';

/// Pure search logic – easy to unit test, no Flutter involved.
List<Product> searchProducts(List<Product> products, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return products;
  return [
    for (final p in products)
      if (p.name.toLowerCase().contains(q)) p,
  ];
}
