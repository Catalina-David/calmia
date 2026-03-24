import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient({http.Client? httpClient, String? baseUrl})
    : _httpClient = httpClient ?? http.Client(),
      baseUrl = baseUrl ?? defaultBaseUrl;

  static const String defaultBaseUrl = String.fromEnvironment(
    'CALMIA_API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  final http.Client _httpClient;
  final String baseUrl;

  Uri resolve(String path) {
    final normalizedBaseUrl = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBaseUrl$normalizedPath');
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    late final http.Response response;

    try {
      response = await _httpClient.get(
        resolve(path),
        headers: const {'Accept': 'application/json'},
      );
    } catch (_) {
      throw const ApiException(
        'Could not reach the Calmia backend. Check the base URL and that the server is running.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        'Backend request failed with status ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }

    final decodedBody = jsonDecode(response.body);
    if (decodedBody is! Map<String, dynamic>) {
      throw const ApiException('Backend returned an unexpected response body.');
    }

    return decodedBody;
  }
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
