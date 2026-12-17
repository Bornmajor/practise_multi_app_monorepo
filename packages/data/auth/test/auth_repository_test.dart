import 'package:api_client/api_client.dart';
import 'package:auth/auth.dart';
import 'package:core/core.dart';
import 'package:domain/domain.dart';
import 'package:fake_backend/fake_backend.dart';
import 'package:test/test.dart';

void main() {
  late ApiClient api;

  setUp(() => api = ApiClient(transport: FakeBackend(latency: Duration.zero)));

  test('customer signs into the customer app and gets a session', () async {
    final auth = AuthRepository(api: api, appRole: Role.customer);
    final result = await auth.signIn(
      SeedAccounts.customerEmail,
      SeedAccounts.password,
    );

    expect(result, isA<Success<User>>());
    expect(auth.currentUser!.name, 'Amina');
    expect(api.hasSession, isTrue);
  });

  test(
    'courier account is refused by the customer app – no session kept',
    () async {
      final auth = AuthRepository(api: api, appRole: Role.customer);
      final result = await auth.signIn(
        SeedAccounts.courierEmail,
        SeedAccounts.password,
      );

      expect((result as Failure).message, contains('courier account'));
      expect(auth.isSignedIn, isFalse);
      expect(api.hasSession, isFalse);
    },
  );

  test('wrong password passes the server message through', () async {
    final auth = AuthRepository(api: api, appRole: Role.admin);
    final result = await auth.signIn(SeedAccounts.adminEmail, 'wrong');
    expect((result as Failure).statusCode, 401);
  });

  test('empty fields fail before calling the server', () async {
    final auth = AuthRepository(api: api, appRole: Role.admin);
    final result = await auth.signIn('', '');
    expect((result as Failure).statusCode, isNull);
  });

  test('sign out clears the session', () async {
    final auth = AuthRepository(api: api, appRole: Role.courier);
    await auth.signIn(SeedAccounts.courierEmail, SeedAccounts.password);
    auth.signOut();
    expect(auth.isSignedIn, isFalse);
    expect(api.hasSession, isFalse);
  });
}
