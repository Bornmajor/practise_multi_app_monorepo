import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('order total is the sum of its lines', () {
    const order = Order(
      id: 'o',
      customerId: 'c',
      status: OrderStatus.placed,
      items: [
        OrderItem(productId: 'a', name: 'A', unitPriceCents: 250, quantity: 2),
        OrderItem(productId: 'b', name: 'B', unitPriceCents: 100, quantity: 3),
      ],
    );
    expect(order.totalCents, 800);
  });

  test('order survives a JSON round trip', () {
    const order = Order(
      id: 'o',
      customerId: 'c',
      courierId: 'k',
      status: OrderStatus.pickedUp,
      items: [
        OrderItem(productId: 'a', name: 'A', unitPriceCents: 250, quantity: 2),
      ],
    );
    final copy = Order.fromJson(order.toJson());
    expect(copy.status, OrderStatus.pickedUp);
    expect(copy.courierId, 'k');
    expect(copy.totalCents, 500);
  });

  test('user and product round trip', () {
    const user = User(id: 'u', name: 'N', role: Role.courier);
    const product = Product(id: 'p', name: 'P', priceCents: 99);
    expect(User.fromJson(user.toJson()), user);
    expect(Product.fromJson(product.toJson()), product);
  });

  test('formatCents uses integer maths', () {
    expect(formatCents(1250), '12.50');
    expect(formatCents(5), '0.05');
    expect(formatCents(-300), '-3.00');
  });
}
