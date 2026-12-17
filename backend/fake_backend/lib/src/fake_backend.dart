import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';
import 'package:fake_backend/src/seed_data.dart';

/// An in-memory server. Every endpoint checks WHO is calling (from the token)
/// and WHAT their role allows – exactly what a real backend must do, because
/// anyone can call an API directly, bypassing the apps.
///
/// Endpoints
///   POST  /auth/login                  anyone            → {token, user}
///   GET   /products                    signed in         → [product]
///   POST  /orders                      customer          → order
///   GET   /orders/mine                 customer, courier → [order]
///   GET   /orders/{id}                 owner, assigned courier, admin
///   GET   /courier/jobs                courier           → [order]
///   POST  /courier/jobs/{id}/accept    courier           → order
///   PATCH /orders/{id}/status          assigned courier, admin
///   GET   /admin/users                 admin             → [user]
///   GET   /admin/orders                admin             → [order]
///   GET   /admin/stats                 admin             → {…}
class FakeBackend implements ApiTransport {
  FakeBackend({this.latency = const Duration(milliseconds: 300)}) {
    for (final s in seedUsers()) {
      _accounts[s.email] = s;
      _users[s.user.id] = s.user;
    }
    for (final p in seedProducts()) {
      _products[p.id] = p;
    }
    for (final o in seedOrders()) {
      _orders[o.id] = o;
    }
  }

  /// Simulated network delay, so the apps show loading states. Tests use zero.
  final Duration latency;

  // ── the "database" ──────────────────────────────────────────────────────
  final _accounts = <String, SeedUser>{}; // email → account
  final _users = <String, User>{}; // id → user
  final _products = <String, Product>{};
  final _orders = <String, Order>{};
  final _sessions = <String, String>{}; // token → user id
  var _nextToken = 0;
  var _nextOrder = 100;

  @override
  Future<ApiResponse> send(ApiRequest request) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);

    final segments = request.path
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();
    final me = _sessions[request.token];
    final user = me == null ? null : _users[me];

    // Only login works without a session.
    if ((request.method, segments) case (ApiMethod.post, ['auth', 'login'])) {
      return _login(request.body);
    }
    if (user == null) return _error(401, 'Please sign in.');

    return switch ((request.method, segments)) {
      (ApiMethod.get, ['products']) => _ok([
        for (final p in _products.values) p.toJson(),
      ]),
      (ApiMethod.post, ['orders']) => _placeOrder(user, request.body),
      (ApiMethod.get, ['orders', 'mine']) => _myOrders(user),
      (ApiMethod.get, ['orders', final id]) => _getOrder(user, id),
      (ApiMethod.patch, ['orders', final id, 'status']) => _updateStatus(
        user,
        id,
        request.body,
      ),
      (ApiMethod.get, ['courier', 'jobs']) => _openJobs(user),
      (ApiMethod.post, ['courier', 'jobs', final id, 'accept']) => _acceptJob(
        user,
        id,
      ),
      (ApiMethod.get, ['admin', ...final rest]) => _admin(user, rest),
      _ => _error(404, 'No such endpoint: ${request.path}'),
    };
  }

  // ── auth ────────────────────────────────────────────────────────────────
  ApiResponse _login(Object? body) {
    if (body case {'email': final String email, 'password': final String pw}) {
      final account = _accounts[email.trim().toLowerCase()];
      if (account != null && account.password == pw) {
        final token = 'token-${_nextToken++}-${account.user.id}';
        _sessions[token] = account.user.id;
        return _ok({'token': token, 'user': account.user.toJson()});
      }
    }
    // Same message for "no such email" and "wrong password" – don't help attackers.
    return _error(401, 'Wrong email or password.');
  }

  // ── orders ──────────────────────────────────────────────────────────────
  ApiResponse _placeOrder(User user, Object? body) {
    if (user.role != Role.customer) {
      return _error(403, 'Only customers can place orders.');
    }
    if (body case {'items': final List lines} when lines.isNotEmpty) {
      final items = <OrderItem>[];
      for (final line in lines) {
        if (line case {
          'productId': final String productId,
          'quantity': final int quantity,
        } when quantity > 0) {
          final product = _products[productId];
          if (product == null) {
            return _error(400, 'Unknown product $productId.');
          }
          // The PRICE comes from the server's database, never from the app.
          items.add(
            OrderItem(
              productId: product.id,
              name: product.name,
              unitPriceCents: product.priceCents,
              quantity: quantity,
            ),
          );
        } else {
          return _error(400, 'Each item needs a productId and quantity > 0.');
        }
      }
      final order = Order(
        id: 'o${_nextOrder++}',
        customerId: user.id,
        items: items,
        status: OrderStatus.placed,
      );
      _orders[order.id] = order;
      return _ok(order.toJson(), 201);
    }
    return _error(400, 'An order needs at least one item.');
  }

  ApiResponse _myOrders(User user) => switch (user.role) {
    Role.customer => _orderList((o) => o.customerId == user.id),
    Role.courier => _orderList((o) => o.courierId == user.id),
    Role.admin => _error(403, 'Admins use /admin/orders.'),
  };

  ApiResponse _getOrder(User user, String id) {
    final order = _orders[id];
    final canSee =
        order != null &&
        switch (user.role) {
          Role.customer => order.customerId == user.id,
          Role.courier => order.courierId == user.id,
          Role.admin => true,
        };
    // 404 (not 403) for other people's orders: don't even confirm they exist.
    return canSee ? _ok(order.toJson()) : _error(404, 'Order not found.');
  }

  ApiResponse _updateStatus(User user, String id, Object? body) {
    final order = _orders[id];
    if (order == null) return _error(404, 'Order not found.');
    if (body case {'status': final String raw}) {
      final next = OrderStatus.values.asNameMap()[raw];
      if (next == null) return _error(400, 'Unknown status $raw.');

      final allowed = switch (user.role) {
        Role.courier =>
          order.courierId == user.id &&
              ((order.status == OrderStatus.preparing &&
                      next == OrderStatus.pickedUp) ||
                  (order.status == OrderStatus.pickedUp &&
                      next == OrderStatus.delivered)),
        Role.admin => order.status != OrderStatus.delivered,
        Role.customer => false,
      };
      if (!allowed) {
        return _error(
          403,
          'Not allowed to move order from ${order.status.name} to ${next.name}.',
        );
      }
      final updated = order.copyWith(status: next);
      _orders[id] = updated;
      return _ok(updated.toJson());
    }
    return _error(400, 'Body must be {"status": "..."}.');
  }

  // ── courier ─────────────────────────────────────────────────────────────
  ApiResponse _openJobs(User user) {
    if (user.role != Role.courier) return _error(403, 'Couriers only.');
    return _orderList(
      (o) =>
          o.courierId == null &&
          (o.status == OrderStatus.placed || o.status == OrderStatus.preparing),
    );
  }

  ApiResponse _acceptJob(User user, String id) {
    if (user.role != Role.courier) return _error(403, 'Couriers only.');
    final order = _orders[id];
    if (order == null) return _error(404, 'Order not found.');
    if (order.courierId != null) {
      return _error(409, 'Another courier already took this job.');
    }
    final updated = order.copyWith(courierId: user.id);
    _orders[id] = updated;
    return _ok(updated.toJson());
  }

  // ── admin ───────────────────────────────────────────────────────────────
  ApiResponse _admin(User user, List<String> rest) {
    if (user.role != Role.admin) return _error(403, 'Admins only.');
    return switch (rest) {
      ['users'] => _ok([for (final u in _users.values) u.toJson()]),
      ['orders'] => _orderList((_) => true),
      ['stats'] => _ok({
        'users': _users.length,
        'orders': _orders.length,
        'revenueCents': _orders.values
            .where((o) => o.status == OrderStatus.delivered)
            .fold<int>(0, (sum, o) => sum + o.totalCents),
        'byStatus': {
          for (final s in OrderStatus.values)
            s.name: _orders.values.where((o) => o.status == s).length,
        },
      }),
      _ => _error(404, 'No such admin endpoint.'),
    };
  }

  // ── helpers ─────────────────────────────────────────────────────────────
  ApiResponse _orderList(bool Function(Order) where) =>
      _ok([for (final o in _orders.values.where(where)) o.toJson()]);

  static ApiResponse _ok(Object? body, [int code = 200]) =>
      ApiResponse(code, body);

  static ApiResponse _error(int code, String message) =>
      ApiResponse(code, {'error': message});
}
