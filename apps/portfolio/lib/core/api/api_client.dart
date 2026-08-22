import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:portfolio/core/config/app_config.dart';

class ApiClient {
  ApiClient({http.Client? client, this.token}) : _client = client ?? http.Client();

  final http.Client _client;
  String? token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('${AppConfig.apiBaseUrl}$path').replace(queryParameters: query);

  Future<Map<String, dynamic>> getPublicPage({String? previewToken}) async {
    final response = await _client.get(
      _uri('/api/public/page', previewToken == null ? null : {'preview_token': previewToken}),
    );
    _ensureSuccess(response);
    return jsonDecode(response.body)['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _client.post(
      _uri('/api/admin/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    _ensureSuccess(response);
    return jsonDecode(response.body)['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _client.get(_uri('/api/admin/dashboard'), headers: _headers);
    _ensureSuccess(response);
    return jsonDecode(response.body)['data'] as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getAdminPage() async {
    final response = await _client.get(_uri('/api/admin/page'), headers: _headers);
    _ensureSuccess(response);
    return jsonDecode(response.body)['data'] as Map<String, dynamic>;
  }

  Future<String> getPreviewToken() async {
    final response = await _client.get(_uri('/api/admin/preview-token'), headers: _headers);
    _ensureSuccess(response);
    return jsonDecode(response.body)['data']['preview_token'] as String;
  }

  Future<int> publishAll() async {
    final response = await _client.post(_uri('/api/admin/publish'), headers: _headers);
    _ensureSuccess(response);
    return jsonDecode(response.body)['data']['published_count'] as int;
  }

  Future<void> updateProfile(Map<String, dynamic> payload) async {
    final response = await _client.put(
      _uri('/api/admin/profile'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    _ensureSuccess(response);
  }

  Future<void> updateSeo(Map<String, dynamic> payload) async {
    final response = await _client.put(
      _uri('/api/admin/seo-settings'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    _ensureSuccess(response);
  }

  Future<List<dynamic>> listServices() async {
    final response = await _client.get(_uri('/api/admin/services'), headers: _headers);
    _ensureSuccess(response);
    return jsonDecode(response.body)['data'] as List<dynamic>;
  }

  Future<void> createService(Map<String, dynamic> payload) async {
    final response = await _client.post(
      _uri('/api/admin/services'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    _ensureSuccess(response);
  }

  Future<void> submitContact(Map<String, dynamic> payload) async {
    final response = await _client.post(
      _uri('/api/public/contact'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 400) {
      throw ApiException(response.statusCode, response.body);
    }
  }
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.body);
  final int statusCode;
  final String body;

  @override
  String toString() => 'ApiException($statusCode): $body';
}
