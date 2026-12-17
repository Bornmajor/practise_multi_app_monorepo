/// BACKEND · fake_backend
///
/// Pretends to be the server for all three apps: ONE database, ALL users.
/// It decides who may see and do what – the apps are never trusted.
library;

export 'src/fake_backend.dart';
export 'src/seed_data.dart' show SeedAccounts;
