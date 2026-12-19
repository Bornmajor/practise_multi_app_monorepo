import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:domain/domain.dart';

class UsersRepository {
  const UsersRepository(this._api);

  final ApiClient _api;

  Future<Result<List<User>>> fetchUsers() async =>
      (await _api.get('/admin/users')).map(
        (json) => [
          for (final u in (json! as List).cast<Map<String, dynamic>>())
            User.fromJson(u),
        ],
      );
}
