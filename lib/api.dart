import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.status, this.message);
  final int status;
  final String message;
  @override
  String toString() => message;
}

class MomApi {
  MomApi();

  String? token;

  static String get baseUrl {
    const fromEnv = String.fromEnvironment('ENKHEKH_API_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'https://ehback.teensclub.mn';
    }
    return 'https://ehback.teensclub.mn';
  }

  Future<Map<String, dynamic>> request(
    String path, {
    String method = 'GET',
    Object? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
    };
    final encoded = body == null ? null : jsonEncode(body);
    try {
      late http.Response res;
      switch (method) {
        case 'POST':
          res = await http.post(uri, headers: headers, body: encoded).timeout(const Duration(seconds: 12));
          break;
        case 'PATCH':
          res = await http.patch(uri, headers: headers, body: encoded).timeout(const Duration(seconds: 12));
          break;
        default:
          res = await http.get(uri, headers: headers).timeout(const Duration(seconds: 12));
      }
      final decoded = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body);
      final map = decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
      if (res.statusCode >= 400) {
        throw ApiException(res.statusCode, '${map['error'] ?? 'Алдаа гарлаа.'}');
      }
      return map;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(0, 'Сервер хариу өгсөнгүй. ($baseUrl)');
    } on http.ClientException {
      throw ApiException(0, 'Серверт холбогдож чадсангүй. ($baseUrl)');
    } catch (_) {
      throw ApiException(0, 'Серверт холбогдож чадсангүй. ($baseUrl)');
    }
  }

  Future<Map<String, dynamic>> get(String path) => request(path);
  Future<Map<String, dynamic>> post(String path, [Object? body]) => request(path, method: 'POST', body: body ?? {});
  Future<Map<String, dynamic>> patch(String path, Object body) => request(path, method: 'PATCH', body: body);
}
