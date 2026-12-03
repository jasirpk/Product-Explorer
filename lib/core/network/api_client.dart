import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:product_explorer/core/constants/api_constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  final http.Client _clint;

  ApiClient({http.Client? client}) : _clint = client ?? http.Client();

  Future<Map<String, dynamic>> get(String endpoint) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');

    if (kDebugMode) {
      debugPrint(url.toString());
    }

    try {
      final response = await _clint
          .get(url)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));

        if (decoded is Map<String, dynamic>) {
          return decoded;
        }

        throw const ApiException('Invalid API response format');
      }

      throw ApiException(
        'Request failed with status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException('Unable to connect to the server');
    } catch (e) {
      if (e is Exception) rethrow;
      throw const ApiException('something went wrong');
    }
  }

  Future<List<dynamic>> getList(String endPoint) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endPoint');

    try {
      final response = await _clint
          .get(url)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));

        if (decoded is List<dynamic>) {
          return decoded;
        }
        throw const ApiException('Invalid Api response format');
      }
      throw ApiException(
        'Request failed with status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException("Invalid JSON response");
    } on http.ClientException {
      throw const ApiException('Unable to connect to the server');
    }
  }

  void close() {
    _clint.close();
  }
}
