import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:fake_backend/fake_backend.dart';
import 'package:test/test.dart';

/// Every test starts with a fresh database.
late FakeBackend backend;

/// Signs in on a NEW client (= a different phone / app) and returns it.
Future<ApiClient> signedIn(String email) async {
  final client = ApiClient(transport: backend);
  final result = await client.post('/auth/login', {
    'email': email,
    'password': SeedAccounts.password,
  });
  final body = (result as Success).value! as Map;
  return client..setToken(body['token'] as String);
}

int? codeOf(Result<Object?> r) => switch (r) {
  Success() => 200,
  Failure(:final statusCode) => statusCode,
};

void main() {
  setUp(() => backend = FakeBackend(latency: Duration.zero));

  group('authentication', () {
    test('wrong password → 401 with a vague message', () async {
      final client = ApiClient(transport: backend);
      final r = await client.post('/auth/login', {
        'email': SeedAccounts.customerEmail,
        'password': 'nope',
      });
      expect(codeOf(r), 401);
      expect((r as Failure).message, 'Wrong email or password.');
    });

    test('no token → 401 on everything except login', () async {
      final r = await ApiClient(transport: backend).get('/products');
      expect(codeOf(r), 401);
    });
  });

  group('role enforcement – the backend, not the app, decides', () {
    test('customer cannot call admin endpoints', () async {
      final customer = await signedIn(SeedAccounts.customerEmail);
      expect(codeOf(await customer.get('/admin/users')), 403);
      expect(codeOf(await customer.get('/admin/stats')), 403);
    });

    test('courier cannot place orders or see admin data', () async {
      final courier = await signedIn(SeedAccounts.courierEmail);
      expect(
        codeOf(
          await courier.post('/orders', {
            'items': [
              {'productId': 'p1', 'quantity': 1},
            ],
          }),
        ),
        403,
      );
      expect(codeOf(await courier.get('/admin/users')), 403);
    });

    test('customer cannot see courier jobs', () async {
      final customer = await signedIn(SeedAccounts.customerEmail);
      expect(codeOf(await customer.get('/courier/jobs')), 403);
    });

    test(
      "customer cannot see another customer's order (404, not 403)",
      () async {
        final amina = await signedIn(SeedAccounts.customerEmail);
        // o1 belongs to Juma (seed data).
        expect(codeOf(await amina.get('/orders/o1')), 404);
      },
    );

    test('admin can see everything', () async {
      final admin = await signedIn(SeedAccounts.adminEmail);
      final users = (await admin.get('/admin/users') as Success).value! as List;
      expect(users, hasLength(4));
      expect(codeOf(await admin.get('/orders/o1')), 200);
    });
  });

  group('business rules', () {
    test('price comes from the server, not from the app', () async {
      final customer = await signedIn(SeedAccounts.customerEmail);
      final r = await customer.post('/orders', {
        'items': [
          // A hacked app sends a fake price – it is ignored.
          {'productId': 'p1', 'quantity': 2, 'unitPriceCents': 1},
        ],
      });
      final order = (r as Success).value! as Map;
      final item = (order['items'] as List).single as Map;
      expect(item['unitPriceCents'], 1200);
      expect(order['status'], 'placed');
    });

    test('only one courier can accept a job', () async {
      final first = await signedIn(SeedAccounts.courierEmail);
      final second = await signedIn(SeedAccounts.courierEmail); // 2nd device
      expect(codeOf(await first.post('/courier/jobs/o1/accept')), 200);
      expect(codeOf(await second.post('/courier/jobs/o1/accept')), 409);
    });

    test('courier delivery flow: accept → pickedUp → delivered', () async {
      final courier = await signedIn(SeedAccounts.courierEmail);
      await courier.post('/courier/jobs/o1/accept');

      // Can't skip a step.
      expect(
        codeOf(
          await courier.patch('/orders/o1/status', {'status': 'delivered'}),
        ),
        403,
      );
      expect(
        codeOf(
          await courier.patch('/orders/o1/status', {'status': 'pickedUp'}),
        ),
        200,
      );
      expect(
        codeOf(
          await courier.patch('/orders/o1/status', {'status': 'delivered'}),
        ),
        200,
      );

      final admin = await signedIn(SeedAccounts.adminEmail);
      final stats = (await admin.get('/admin/stats') as Success).value! as Map;
      expect(stats['revenueCents'], 2000);
    });

    test('customer sees own orders; courier sees only assigned ones', () async {
      final amina = await signedIn(SeedAccounts.customerEmail);
      await amina.post('/orders', {
        'items': [
          {'productId': 'p3', 'quantity': 1},
        ],
      });
      final mine = (await amina.get('/orders/mine') as Success).value! as List;
      expect(mine, hasLength(1));

      final courier = await signedIn(SeedAccounts.courierEmail);
      final assigned =
          (await courier.get('/orders/mine') as Success).value! as List;
      expect(assigned, isEmpty);
    });
  });
}
