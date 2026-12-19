import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:domain/domain.dart';

class CatalogRepository {
  const CatalogRepository(this._api);

  final ApiClient _api;

  Future<Result<List<Product>>> fetchProducts() async =>
      (await _api.get('/products')).map(
        (json) => [
          for (final p in (json! as List).cast<Map<String, dynamic>>())
            Product.fromJson(p),
        ],
      );
}
