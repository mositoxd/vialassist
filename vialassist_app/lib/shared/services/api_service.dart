import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import 'storage_service.dart';

class ApiService {
  final StorageService _storageService = StorageService();

  final Map<String, String> _defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Uri _buildUri(String endpoint) {
    return Uri.parse('${AppConfig.baseUrl}$endpoint');
  }

  Future<Map<String, String>> _buildHeaders({
    Map<String, String>? headers,
    bool requiresAuth = false,
    bool isMultipart = false,
  }) async {
    final baseHeaders = <String, String>{
      if (!isMultipart) ..._defaultHeaders,
      if (isMultipart) 'Accept': 'application/json',
      ...?headers,
    };

    if (requiresAuth) {
      final token = await _storageService.getAccessToken();
      if (token != null && token.isNotEmpty) {
        baseHeaders['Authorization'] = 'Bearer $token';
      }
    }

    return baseHeaders;
  }

  Future<dynamic> get(
    String endpoint, {
    Map<String, String>? headers,
    bool requiresAuth = false,
  }) async {
    final finalHeaders = await _buildHeaders(
      headers: headers,
      requiresAuth: requiresAuth,
    );

    final response = await http.get(
      _buildUri(endpoint),
      headers: finalHeaders,
    );

    return _handleResponse(response);
  }

  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool requiresAuth = false,
  }) async {
    final finalHeaders = await _buildHeaders(
      headers: headers,
      requiresAuth: requiresAuth,
    );

    final response = await http.post(
      _buildUri(endpoint),
      headers: finalHeaders,
      body: jsonEncode(body ?? {}),
    );

    return _handleResponse(response);
  }

  Future<dynamic> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool requiresAuth = false,
  }) async {
    final finalHeaders = await _buildHeaders(
      headers: headers,
      requiresAuth: requiresAuth,
    );

    final response = await http.patch(
      _buildUri(endpoint),
      headers: finalHeaders,
      body: jsonEncode(body ?? {}),
    );

    return _handleResponse(response);
  }

  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    bool requiresAuth = false,
  }) async {
    final finalHeaders = await _buildHeaders(
      headers: headers,
      requiresAuth: requiresAuth,
    );

    final response = await http.put(
      _buildUri(endpoint),
      headers: finalHeaders,
      body: jsonEncode(body ?? {}),
    );

    return _handleResponse(response);
  }

  Future<dynamic> delete(
    String endpoint, {
    Map<String, String>? headers,
    bool requiresAuth = false,
  }) async {
    final finalHeaders = await _buildHeaders(
      headers: headers,
      requiresAuth: requiresAuth,
    );

    final response = await http.delete(
      _buildUri(endpoint),
      headers: finalHeaders,
    );

    return _handleResponse(response);
  }

  Future<dynamic> multipartPost(
    String endpoint, {
    required Map<String, String> fields,
    File? file,
    String fileField = 'file',
    Map<String, String>? headers,
    bool requiresAuth = false,
  }) async {
    final request = http.MultipartRequest('POST', _buildUri(endpoint));

    final finalHeaders = await _buildHeaders(
      headers: headers,
      requiresAuth: requiresAuth,
      isMultipart: true,
    );

    request.headers.addAll(finalHeaders);
    request.fields.addAll(fields);

    if (file != null) {
      request.files.add(
        await http.MultipartFile.fromPath(fileField, file.path),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  Future<dynamic> multipartPostMultiple(
    String endpoint, {
    required Map<String, String> fields,
    Map<String, List<File>>? files,
    Map<String, String>? headers,
    bool requiresAuth = false,
  }) async {
    final request = http.MultipartRequest('POST', _buildUri(endpoint));

    final finalHeaders = await _buildHeaders(
      headers: headers,
      requiresAuth: requiresAuth,
      isMultipart: true,
    );

    request.headers.addAll(finalHeaders);
    request.fields.addAll(fields);

    if (files != null) {
      for (final entry in files.entries) {
        final fieldName = entry.key;
        final fileList = entry.value;

        for (final file in fileList) {
          request.files.add(
            await http.MultipartFile.fromPath(fieldName, file.path),
          );
        }
      }
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    final dynamic body = _tryDecodeBody(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    throw ApiException(
      message: _extractErrorMessage(body, response.body),
      statusCode: response.statusCode,
      rawBody: response.body,
    );
  }

  dynamic _tryDecodeBody(String rawBody) {
    if (rawBody.trim().isEmpty) return null;

    try {
      return jsonDecode(rawBody);
    } catch (_) {
      return rawBody;
    }
  }

  String _extractErrorMessage(dynamic body, String rawBody) {
    final parsed = _parseErrorData(body).trim();
    if (parsed.isNotEmpty) return parsed;

    final fallback = rawBody.trim();
    if (fallback.isNotEmpty) return fallback;

    return 'Ocurrió un error en la solicitud';
  }

  String _parseErrorData(dynamic data) {
    if (data == null) return '';

    if (data is String) {
      return data.trim();
    }

    if (data is List) {
      final values = data
          .map((e) => _parseErrorData(e))
          .where((e) => e.trim().isNotEmpty)
          .toList();

      return values.join('\n');
    }

    if (data is Map) {
      if (data.containsKey('detail')) {
        final detail = _parseErrorData(data['detail']);
        if (detail.trim().isNotEmpty) return detail;
      }

      if (data.containsKey('message')) {
        final message = _parseErrorData(data['message']);
        if (message.trim().isNotEmpty) return message;
      }

      final lines = <String>[];

      data.forEach((key, value) {
        final parsedValue = _parseErrorData(value).trim();
        if (parsedValue.isEmpty) return;

        lines.add('$key: $parsedValue');
      });

      return lines.join('\n');
    }

    return data.toString().trim();
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  final String rawBody;

  ApiException({
    required this.message,
    required this.statusCode,
    required this.rawBody,
  });

  @override
  String toString() => message;
}