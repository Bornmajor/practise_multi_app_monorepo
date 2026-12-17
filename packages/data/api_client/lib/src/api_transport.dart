import 'package:api_client/src/api_request.dart';

/// Anything that can deliver an [ApiRequest] and return an [ApiResponse].
/// Implemented by the fake backend now, and by an HTTP transport later.
abstract interface class ApiTransport {
  Future<ApiResponse> send(ApiRequest request);
}
