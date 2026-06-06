import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../l10n/app_strings.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 30);

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await _client
          .post(
            uri,
            headers: headers,
            body: jsonEncode(body ?? {}),
          )
          .timeout(_timeout);

      return _parseResponse(response);
    } on SocketException {
      throw ApiException(AppStrings.noInternet);
    } on TimeoutException {
      throw ApiException(AppStrings.connectionTimeout);
    } on http.ClientException {
      throw ApiException(AppStrings.networkError);
    }
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    String? token,
  }) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      final headers = <String, String>{
        'Accept': 'application/json',
      };

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response =
          await _client.get(uri, headers: headers).timeout(_timeout);

      return _parseResponse(response);
    } on SocketException {
      throw ApiException(AppStrings.noInternet);
    } on TimeoutException {
      throw ApiException(AppStrings.connectionTimeout);
    } on http.ClientException {
      throw ApiException(AppStrings.networkError);
    }
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    if (response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'success': true};
      }
      throw ApiException(
        _fallbackMessage(response.statusCode),
        statusCode: response.statusCode,
      );
    }

    Map<String, dynamic> jsonBody;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw ApiException(AppStrings.invalidResponse);
      }
      jsonBody = decoded;
    } catch (_) {
      throw ApiException(
        AppStrings.invalidResponse,
        statusCode: response.statusCode,
      );
    }

    final success = jsonBody['success'] as bool?;
    final statusCode =
        jsonBody['statusCode'] as int? ?? response.statusCode;
    final message = _extractMessage(jsonBody, response.statusCode);

    final isHttpError = response.statusCode >= 400;
    final isApiError = success == false;

    if (isHttpError || isApiError) {
      throw ApiException(message, statusCode: statusCode);
    }

    return jsonBody;
  }

  String _extractMessage(Map<String, dynamic> json, int httpStatus) {
    final message = json['message'];
    if (message != null && message.toString().trim().isNotEmpty) {
      return message.toString();
    }

    final errors = json['errors'];
    if (errors is List && errors.isNotEmpty) {
      return errors.map((e) => e.toString()).join('\n');
    }

    if (errors is Map && errors.isNotEmpty) {
      return errors.values.map((e) => e.toString()).join('\n');
    }

    return _fallbackMessage(httpStatus);
  }

  String _fallbackMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'ভুল অনুরোধ। তথ্য যাচাই করুন।';
      case 401:
        return 'লগইন ব্যর্থ। তথ্য সঠিক নয়।';
      case 403:
        return 'আপনার এই পরীক্ষায় প্রবেশের অনুমতি নেই।';
      case 404:
        return 'তথ্য পাওয়া যায়নি।';
      case 500:
        return 'সার্ভার ত্রুটি। পরে আবার চেষ্টা করুন।';
      default:
        return 'অনুরোধ ব্যর্থ হয়েছে।';
    }
  }

  void dispose() => _client.close();
}
