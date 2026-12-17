/// DATA · api_client
/// The single doorway to the backend. Holds no URLs or secrets itself.
///
///   feature/repository ──► ApiClient ──► ApiTransport ──► backend
///                                          ├─ FakeBackend  (now, in memory)
///                                          └─ HttpTransport (later, real server)
library;

export 'src/api_client.dart';
export 'src/api_request.dart';
export 'src/api_transport.dart';
