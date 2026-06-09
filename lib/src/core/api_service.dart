import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);
  @override
  String toString() => message;
}

class ApiService {
  static String? _token;
  static const _timeout = Duration(seconds: 15);

  static void setToken(String? token) => _token = token;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  static Future<Map<String, dynamic>> get(String path) =>
      _wrap(() => http
          .get(Uri.parse('$apiBaseUrl$path'), headers: _headers)
          .timeout(_timeout));

  static Future<Map<String, dynamic>> post(
          String path, Map<String, dynamic> body) =>
      _wrap(() => http
          .post(Uri.parse('$apiBaseUrl$path'),
              headers: _headers, body: jsonEncode(body))
          .timeout(_timeout));

  static Future<Map<String, dynamic>> put(
          String path, Map<String, dynamic> body) =>
      _wrap(() => http
          .put(Uri.parse('$apiBaseUrl$path'),
              headers: _headers, body: jsonEncode(body))
          .timeout(_timeout));

  static Future<Map<String, dynamic>> delete(String path) =>
      _wrap(() => http
          .delete(Uri.parse('$apiBaseUrl$path'), headers: _headers)
          .timeout(_timeout));

  // Wraps HTTP calls: converts network/timeout errors into ApiException
  // so providers always catch them and can show a message.
  static Future<Map<String, dynamic>> _wrap(
      Future<http.Response> Function() call) async {
    try {
      return _handle(await call());
    } on ApiException {
      rethrow;
    } on SocketException {
      throw ApiException('Impossible de joindre le serveur. Vérifiez que le backend est démarré.');
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre (timeout 15 s).');
    } catch (e) {
      throw ApiException('Erreur réseau : $e');
    }
  }

  static Map<String, dynamic> _handle(http.Response res) {
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    final msg = body['error'] as String? ?? 'Erreur ${res.statusCode}';
    throw ApiException(msg, res.statusCode);
  }
}
