import 'package:domain/domain.dart';

/// A model ONLY this feature uses – so it lives here, not in shared `domain`.
class DashboardStats {
  const DashboardStats({
    required this.users,
    required this.orders,
    required this.revenueCents,
    required this.byStatus,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
    users: json['users'] as int,
    orders: json['orders'] as int,
    revenueCents: json['revenueCents'] as int,
    byStatus: {
      for (final e in (json['byStatus'] as Map<String, dynamic>).entries)
        OrderStatus.values.byName(e.key): e.value as int,
    },
  );

  final int users;
  final int orders;
  final int revenueCents;
  final Map<OrderStatus, int> byStatus;
}
