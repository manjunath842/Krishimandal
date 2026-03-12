import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

typedef TokenProvider = Future<String?> Function();

class ApiService {
  ApiService({
    required this.baseUrl,
    required this.tokenProvider,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final TokenProvider tokenProvider;
  final http.Client _client;

  Uri _uri(String path) {
    if (baseUrl.isEmpty) {
      throw StateError('API_BASE_URL is required for production.');
    }
    return Uri.parse('${baseUrl.replaceFirst(RegExp(r'/$'), '')}$path');
  }

  Future<Map<String, dynamic>> get(String path) async {
    final response = await _client
        .get(_uri(path), headers: await _headers())
        .timeout(const Duration(seconds: 20));
    return _decode(response);
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) async {
    final response = await _client
        .post(
          _uri(path),
          headers: await _headers(idempotencyKey: idempotencyKey),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));
    return _decode(response);
  }

  Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _client
        .put(_uri(path), headers: await _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 30));
    return _decode(response);
  }

  Future<Map<String, dynamic>> patch(
    String path,
    Map<String, dynamic> body, {
    String? idempotencyKey,
  }) async {
    final response = await _client
        .patch(
          _uri(path),
          headers: await _headers(idempotencyKey: idempotencyKey),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));
    return _decode(response);
  }

  Future<void> upload(
    String presignedUrl,
    Uint8List bytes, {
    String contentType = 'image/jpeg',
  }) async {
    final response = await _client
        .put(
          Uri.parse(presignedUrl),
          headers: {'Content-Type': contentType},
          body: bytes,
        )
        .timeout(const Duration(seconds: 60));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, 'Secure upload failed');
    }
  }

  Future<Map<String, String>> _headers({String? idempotencyKey}) async {
    final token = await tokenProvider();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=utf-8',
      'Authorization': ?token == null ? null : 'Bearer $token',
      'Idempotency-Key': ?idempotencyKey,
    };
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
    if (response.body.isEmpty) return <String, dynamic>{};
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
