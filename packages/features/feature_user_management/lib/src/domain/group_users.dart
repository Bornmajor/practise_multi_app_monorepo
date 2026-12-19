import 'package:domain/domain.dart';

/// Users grouped by role (in Role order), each group sorted by name.
Map<Role, List<User>> groupUsersByRole(List<User> users) => {
  for (final role in Role.values)
    role: [
      for (final u in users)
        if (u.role == role) u,
    ]..sort((a, b) => a.name.compareTo(b.name)),
};
