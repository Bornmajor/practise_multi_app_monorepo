enum ApiMethod { get, post, patch }

/// What gets sent to the backend. Shaped like an HTTP request on purpose,
/// so swapping the fake backend for a real one changes nothing above this.
class ApiRequest {
  const ApiRequest({
    required this.method,
    required this.path,
    this.body,
    this.token,
  });

  final ApiMethod method;

  /// e.g. `/orders/42`
  final String path;

  /// JSON-like data (Map / List / String / num / bool / null).
  final Object? body;

  /// Session token. The BACKEND uses it to decide who you are and what you may do.
  final String? token;
}

class ApiResponse {
  const ApiResponse(this.statusCode, [this.body]);

  final int statusCode;
  final Object? body;

  bool get isOk => statusCode >= 200 && statusCode < 300;
}
