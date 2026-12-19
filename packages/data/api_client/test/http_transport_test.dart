import 'dart:convert';
import 'dart:io';

import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:test/test.dart';

void main() {
  late HttpServer server;

  setUp(() async {
    // A tiny local server that echoes what it received.
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      request.response
        ..statusCode = 201
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'method': request.method,
            'path': request.uri.path,
            'auth': request.headers.value(HttpHeaders.authorizationHeader),
            'body': body.isEmpty ? null : jsonDecode(body),
          }),
        );
      await request.response.close();
    });
  });

  tearDown(() => server.close(force: true));

  test('sends method, path, token and JSON body; parses the reply', () async {
    final transport = HttpTransport(baseUrl: 'http://127.0.0.1:${server.port}');
    final response = await transport.send(
      const ApiRequest(
        method: ApiMethod.post,
        path: '/orders',
        body: {'productId': 'p1'},
        token: 'abc',
      ),
    );
    expect(response.statusCode, 201);
    expect(response.body, {
      'method': 'POST',
      'path': '/orders',
      'auth': 'Bearer abc',
      'body': {'productId': 'p1'},
    });
  });

  test('an unreachable server becomes a Failure in ApiClient', () async {
    final port = server.port;
    await server.close(force: true);
    final api = ApiClient(
      transport: HttpTransport(baseUrl: 'http://127.0.0.1:$port'),
    );
    expect(await api.get('/products'), isA<Failure>());
  });
}
