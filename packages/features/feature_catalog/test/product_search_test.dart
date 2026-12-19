import 'package:domain/domain.dart';
import 'package:feature_catalog/src/domain/product_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const products = [
    Product(id: '1', name: 'Chicken biryani', priceCents: 1200),
    Product(id: '2', name: 'Mango juice', priceCents: 250),
  ];

  test('empty query returns everything', () {
    expect(searchProducts(products, '  '), products);
  });

  test('search is case-insensitive', () {
    expect(searchProducts(products, 'MANGO').single.id, '2');
  });
}
