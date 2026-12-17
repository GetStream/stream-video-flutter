import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Makes the HTTP client for each SFU signalling request.
///
/// Every request opens a new connection, and `dart:io` lets one wait for the
/// operating system to give up on it, which takes minutes. Right after a
/// network change such a connection can stall while the call is already
/// connected, holding back ICE candidates and mute states for the whole
/// attempt. [connectTimeout] bounds the DNS lookup, the TCP connect and the
/// TLS handshake together, so a stalled connection fails and is retried.
http.Client Function()? sfuHttpClientFactory({
  required Duration connectTimeout,
}) {
  return () => IOClient(HttpClient()..connectionTimeout = connectTimeout);
}
