import 'package:domain/domain.dart';
import 'package:feature_user_management/src/domain/group_users.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('groups by role and sorts by name', () {
    final groups = groupUsersByRole(const [
      User(id: '1', name: 'Zuhura', role: Role.customer),
      User(id: '2', name: 'Baraka', role: Role.courier),
      User(id: '3', name: 'Amina', role: Role.customer),
    ]);
    expect(groups[Role.customer]!.map((u) => u.name), ['Amina', 'Zuhura']);
    expect(groups[Role.admin], isEmpty);
  });
}
