import 'package:domain/domain.dart';

/// Fake accounts for practice. Not real credentials – this whole package is a
/// development stand-in and is replaced by a real server later.
abstract final class SeedAccounts {
  static const customerEmail = 'amina@customer.test';
  static const otherCustomerEmail = 'juma@customer.test';
  static const courierEmail = 'baraka@courier.test';
  static const adminEmail = 'chausiku@admin.test';
  static const password = 'practise123';
}

class SeedUser {
  const SeedUser(this.user, this.email, this.password);

  final User user;
  final String email;
  final String password;
}

List<SeedUser> seedUsers() => const [
  SeedUser(
    User(id: 'u1', name: 'Amina', role: Role.customer),
    SeedAccounts.customerEmail,
    SeedAccounts.password,
  ),
  SeedUser(
    User(id: 'u2', name: 'Juma', role: Role.customer),
    SeedAccounts.otherCustomerEmail,
    SeedAccounts.password,
  ),
  SeedUser(
    User(id: 'u3', name: 'Baraka', role: Role.courier),
    SeedAccounts.courierEmail,
    SeedAccounts.password,
  ),
  SeedUser(
    User(id: 'u4', name: 'Chausiku', role: Role.admin),
    SeedAccounts.adminEmail,
    SeedAccounts.password,
  ),
];

List<Product> seedProducts() => const [
  Product(id: 'p1', name: 'Chicken biryani', priceCents: 1200),
  Product(id: 'p2', name: 'Beef pilau', priceCents: 1000),
  Product(id: 'p3', name: 'Chapati (x2)', priceCents: 300),
  Product(id: 'p4', name: 'Mango juice', priceCents: 250),
  Product(id: 'p5', name: 'Samosa (x3)', priceCents: 450),
];

/// One order already waiting, so the courier app has a job on first launch.
List<Order> seedOrders() => const [
  Order(
    id: 'o1',
    customerId: 'u2',
    status: OrderStatus.preparing,
    items: [
      OrderItem(
        productId: 'p2',
        name: 'Beef pilau',
        unitPriceCents: 1000,
        quantity: 2,
      ),
    ],
  ),
];
