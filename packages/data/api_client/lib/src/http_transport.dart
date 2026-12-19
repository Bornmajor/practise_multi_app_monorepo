import 'dart:convert';
import 'dart:io';

import 'package:api_client/src/api_request.dart';
import 'package:api_client/src/api_transport.dart';

/// Sends requests to a real server over HTTP(S), as JSON.
/// Used by staging and prod builds; dev uses the in-memory FakeBackend.
///
/// Uses `dart:io`, so it runs on Android, iOS and desktop (not web).
class HttpTransport implements ApiTransport {
  HttpTransport({
    required this.baseUrl,
    HttpClient? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? HttpClient();

  /// e.g. `https://api.example.com` (no trailing slash).
  final String baseUrl;
  final Duration timeout;
  final HttpClient _client;

  @override
  Future<ApiResponse> send(ApiRequest request) async {
    final uri = Uri.parse('$baseUrl${request.path}');
    final httpRequest = await _client
        .openUrl(request.method.name.toUpperCase(), uri)
        .timeout(timeout);
    httpRequest.headers.contentType = ContentType.json;
    final token = request.token;
    if (token != null) {
      httpRequest.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    if (request.body != null) {
      httpRequest.write(jsonEncode(request.body));
    }
    final response = await httpRequest.close().timeout(timeout);
    final text = await response.transform(utf8.decoder).join();
    return ApiResponse(
      response.statusCode,
      text.isEmpty ? null : jsonDecode(text),
    );
  }
}
