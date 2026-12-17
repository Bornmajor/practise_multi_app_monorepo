import 'package:api_client/src/api_request.dart';
import 'package:api_client/src/api_transport.dart';
import 'package:core/core.dart';

/// Sends requests, attaches the session token, and turns every outcome –
/// including errors and crashes – into a [Result]. Callers never see exceptions.
class ApiClient {
  ApiClient({required ApiTransport transport}) : _transport = transport;

  final ApiTransport _transport;
  String? _token;

  bool get hasSession => _token != null;

  /// Called by `auth` after a successful sign-in.
  // ignore: use_setters_to_change_properties
  void setToken(String token) => _token = token;

  void clearToken() => _token = null;

  Future<Result<Object?>> get(String path) => _send(ApiMethod.get, path);

  Future<Result<Object?>> post(String path, [Object? body]) =>
      _send(ApiMethod.post, path, body);

  Future<Result<Object?>> patch(String path, [Object? body]) =>
      _send(ApiMethod.patch, path, body);

  Future<Result<Object?>> _send(
    ApiMethod method,
    String path, [
    Object? body,
  ]) async {
    final ApiResponse response;
    try {
      response = await _transport.send(
        ApiRequest(method: method, path: path, body: body, token: _token),
      );
    } on Object {
      return const Failure(
        'Could not reach the server. Check your connection.',
      );
    }

    if (response.isOk) return Success(response.body);

    final code = response.statusCode;
    final serverMessage = switch (response.body) {
      {'error': final String message} => message,
      _ => null,
    };
    return Failure(serverMessage ?? _defaultMessage(code), statusCode: code);
  }

  static String _defaultMessage(int code) => switch (code) {
    401 => 'Please sign in again.',
    403 => 'You are not allowed to do this.',
    404 => 'Not found.',
    409 => 'This was changed by someone else.',
    _ => 'Something went wrong (code $code).',
  };
}
