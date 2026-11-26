import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:medinfo/core/constants/api_constants.dart';
import 'package:medinfo/core/error/exceptions.dart';
import 'package:medinfo/core/storage/token_storage.dart';


typedef HttpHeadersMap = Map<String, String>;

class ApiClient {
  final http.Client _client;
  final TokenStorage _tokenStorage;

  ApiClient({
    http.Client? client,
    required TokenStorage tokenStorage,
  })  : _client = client ?? http.Client(),
        _tokenStorage = tokenStorage;

  Future<HttpHeadersMap> _buildHeaders({bool requiresAuth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
    };

    if (requiresAuth) {
      final token = await _tokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Token $token';
      }
    }

    return headers;
  }

  Future<dynamic> get(
    String endpoint, {
    bool requiresAuth = false,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    try {
      final headers = await _buildHeaders(requiresAuth: requiresAuth);
      final response = await _client
          .get(uri, headers: headers)
          .timeout(ApiConstants.requestTimeout);

      return _processResponse(response);
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException('Le serveur met trop de temps à répondre.');
    }
  }

  Future<dynamic> post(
    String endpoint, {
    required Map<String, dynamic> body,
    bool requiresAuth = false,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    try {
      final headers = await _buildHeaders(requiresAuth: requiresAuth);
      final response = await _client
          .post(
            uri,
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(ApiConstants.requestTimeout);

      return _processResponse(response);
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException('Le serveur met trop de temps à répondre.');
    }
  }

  dynamic _processResponse(http.Response response) {
    final decodedBody = response.body.isNotEmpty
        ? jsonDecode(utf8.decode(response.bodyBytes))
        : null;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decodedBody;
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw UnauthorizedException(_extractErrorMessage(decodedBody));
    }

    throw ServerException(
      statusCode: response.statusCode,
      message: _extractErrorMessage(decodedBody),
    );
  }

  String _extractErrorMessage(dynamic data) {
    if (data == null) return 'Erreur inconnue du serveur.';
    if (data is String) return data;
    if (data is Map<String, dynamic>) {
      if (data.containsKey('detail')) {
        return data['detail'].toString();
      }
      if (data.containsKey('error')) {
        return data['error'].toString();
      }
      // Récupère le premier message d'erreur de validation DRF (ex: {"username": ["..."]})
      for (final value in data.values) {
        if (value is List && value.isNotEmpty) {
          return value.first.toString();
        }
        if (value is String && value.isNotEmpty) {
          return value;
        }
      }
    }
    return 'Une erreur est survenue lors de la requête.';
  }
}