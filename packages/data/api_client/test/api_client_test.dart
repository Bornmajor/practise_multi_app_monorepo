import 'package:api_client/api_client.dart';
import 'package:core/core.dart';
import 'package:test/test.dart';

/// A transport we fully control, to test ApiClient on its own.
class _StubTransport implements ApiTransport {
  _StubTransport(this.respond);

  final ApiResponse Function(ApiRequest) respond;
  ApiRequest? last;

  @override
  Future<ApiResponse> send(ApiRequest request) async {
    last = request;
    return respond(request);
  }
}

void main() {
  test('success returns the body', () async {
    final client = ApiClient(
      transport: _StubTransport((_) => const ApiResponse(200, {'a': 1})),
    );
    final result = await client.get('/x');
    expect(result, isA<Success<Object?>>());
    expect((result as Success).value, {'a': 1});
  });

  test(
    'attaches the token after setToken, removes it after clearToken',
    () async {
      final transport = _StubTransport((_) => const ApiResponse(200));
      final client = ApiClient(transport: transport)..setToken('t1');
      await client.get('/x');
      expect(transport.last!.token, 't1');

      client.clearToken();
      await client.get('/x');
      expect(transport.last!.token, isNull);
    },
  );

  test('server error message is passed through with its status code', () async {
    final client = ApiClient(
      transport: _StubTransport(
        (_) => const ApiResponse(403, {'error': 'Admins only'}),
      ),
    );
    final result = await client.get('/admin/users') as Failure;
    expect(result.statusCode, 403);
    expect(result.message, 'Admins only');
  });

  test(
    'a crashing transport becomes a friendly Failure, not an exception',
    () async {
      final client = ApiClient(
        transport: _StubTransport((_) => throw StateError('socket closed')),
      );
      final result = await client.get('/x') as Failure;
      expect(result.statusCode, isNull);
      expect(result.message, contains('Could not reach the server'));
    },
  );
}
