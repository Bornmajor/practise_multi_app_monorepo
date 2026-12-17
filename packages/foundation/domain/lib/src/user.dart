/// Which app a user belongs to. The BACKEND enforces this on every request;
/// apps use it only to refuse sign-in with the wrong kind of account.
enum Role { customer, courier, admin }

class User {
  const User({required this.id, required this.name, required this.role});

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    name: json['name'] as String,
    role: Role.values.byName(json['role'] as String),
  );

  final String id;
  final String name;
  final Role role;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'role': role.name};

  @override
  bool operator ==(Object other) =>
      other is User &&
      other.id == id &&
      other.name == name &&
      other.role == role;

  @override
  int get hashCode => Object.hash(id, name, role);

  @override
  String toString() => 'User($id, $name, ${role.name})';
}
