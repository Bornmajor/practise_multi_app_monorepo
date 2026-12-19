import 'package:domain/domain.dart';
import 'package:feature_admin_dashboard/src/domain/dashboard_stats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the backend stats payload', () {
    final stats = DashboardStats.fromJson({
      'users': 4,
      'orders': 1,
      'revenueCents': 0,
      'byStatus': {'placed': 0, 'preparing': 1},
    });
    expect(stats.users, 4);
    expect(stats.byStatus[OrderStatus.preparing], 1);
  });
}
