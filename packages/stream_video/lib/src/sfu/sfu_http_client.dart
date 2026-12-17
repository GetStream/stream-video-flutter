import 'package:http/http.dart' as http;

/// Makes the HTTP client for each SFU signalling request, or returns `null`
/// to leave the platform's default client in place.
///
/// On web the browser opens and reuses the connections, so there is nothing
/// to bound.
http.Client Function()? sfuHttpClientFactory({
  required Duration connectTimeout,
}) {
  return null;
}
