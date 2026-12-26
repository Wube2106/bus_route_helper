import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Represents an unsuccessful or invalid REST API response.
class RouteApiException implements Exception {
  const RouteApiException({
    required this.message,
    this.statusCode,
    this.code,
  });

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => 'RouteApiException: $message'
      '${statusCode == null ? '' : ' (HTTP $statusCode)'}';
}

/// HTTP data source for the Bus Route Helper REST API.
class RouteApiDataSource {
  RouteApiDataSource({
    required this.client,
    required String baseUrl,
    this.timeout = const Duration(seconds: 10),
  }) : baseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');

  final http.Client client;
  final String baseUrl;
  final Duration timeout;

  Future<List<Map<String, dynamic>>> getRoutes() async {
    final data = await _get('/routes');
    return _readItems(data);
  }

  Future<Map<String, dynamic>> getRoute(String routeId) async {
    final data = await _get('/routes/${Uri.encodeComponent(routeId)}');
    return _readObject(data);
  }

  Future<List<Map<String, dynamic>>> getStops({String query = ''}) async {
    final uri = Uri.parse('$baseUrl/stops').replace(
      queryParameters: {'query': query},
    );
    final data = await _getUri(uri);
    return _readItems(data);
  }

  Future<Map<String, dynamic>> _get(String path) {
    return _getUri(Uri.parse('$baseUrl$path'));
  }

  Future<Map<String, dynamic>> _getUri(Uri uri) async {
    try {
      final response = await client
          .get(
            uri,
            headers: const {'Accept': 'application/json'},
          )
          .timeout(timeout);

      final body = utf8.decode(response.bodyBytes);

      dynamic decoded;
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        throw RouteApiException(
          message: 'The server returned an invalid JSON response.',
          statusCode: response.statusCode,
          code: 'invalid_json',
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = decoded is Map ? decoded['detail'] : null;
        final message = detail is Map
            ? detail['message']?.toString()
            : null;
        final code = detail is Map ? detail['code']?.toString() : null;

        throw RouteApiException(
          message: message ?? 'The server request failed.',
          statusCode: response.statusCode,
          code: code ?? 'http_error',
        );
      }

      return _readObject(decoded);
    } on RouteApiException {
      rethrow;
    } on TimeoutException {
      throw const RouteApiException(
        message: 'The route server took too long to respond.',
        code: 'connection_error',
      );
    } on SocketException catch (error) {
      throw RouteApiException(
        message: 'Could not connect to the route server: ${error.message}',
        code: 'connection_error',
      );
    } on http.ClientException catch (error) {
      throw RouteApiException(
        message: 'Could not connect to the route server: ${error.message}',
        code: 'connection_error',
      );
    } on FormatException {
      throw const RouteApiException(
        message: 'The server response contains invalid data.',
        code: 'invalid_response',
      );
    }
  }

  Map<String, dynamic> _readObject(dynamic value) {
    if (value is Map<String, dynamic>) return value;

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw const RouteApiException(
      message: 'The server returned data in an unexpected format.',
      code: 'invalid_response',
    );
  }

  List<Map<String, dynamic>> _readItems(Map<String, dynamic> response) {
    final items = response['items'];

    if (items is! List) {
      throw const RouteApiException(
        message: 'The server response is missing its items list.',
        code: 'invalid_response',
      );
    }

    return items.map(_readObject).toList();
  }
}
