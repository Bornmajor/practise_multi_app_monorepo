import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:domain/domain.dart';

/// Signs a user in for ONE specific app.
///
/// Each app creates this with its own [appRole]:
///   customer_app → AuthRepository(api: …, appRole: Role.customer)
///
/// Signing into the customer app with a courier account is refused here. That
/// is about user experience (a clear message). SECURITY still comes from the
/// backend, which checks the role on every request anyway.
class AuthRepository {
  AuthRepository({required ApiClient api, required this.appRole}) : _api = api;

  final ApiClient _api;
  final Role appRole;
  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;

  Future<Result<User>> signIn(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return const Failure('Enter your email and password.');
    }

    final result = await _api.post('/auth/login', {
      'email': email.trim(),
      'password': password,
    });

    switch (result) {
      case Failure(:final message, :final statusCode):
        return Failure(message, statusCode: statusCode);
      case Success(:final value):
        if (value case {
          'token': final String token,
          'user': final Map<String, dynamic> userJson,
        }) {
          final user = User.fromJson(userJson);
          if (user.role != appRole) {
            return Failure(
              'This is a ${user.role.name} account. '
              'Please use the ${user.role.name} app.',
            );
          }
          _api.setToken(token);
          _currentUser = user;
          return Success(user);
        }
        return const Failure('Unexpected response from the server.');
    }
  }

  void signOut() {
    _api.clearToken();
    _currentUser = null;
  }
}
