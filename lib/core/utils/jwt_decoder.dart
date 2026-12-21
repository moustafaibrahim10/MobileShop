import 'dart:convert';

class JwtDecoder {
  JwtDecoder._();

  static Map<String, dynamic>? decode(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final payloadString = utf8.decode(base64Url.decode(normalized));
      return jsonDecode(payloadString) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static String? getStatus(String token) {
    final payload = decode(token);
    if (payload == null) return null;
    final status = payload['Status'] ?? payload['status'];
    return status?.toString();
  }
}
