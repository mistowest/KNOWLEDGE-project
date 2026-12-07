import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient(this.baseUrl);

  final String baseUrl;
  final http.Client _client = http.Client();

  Future<List<Map<String, dynamic>>> list(String resource) async {
    final response = await _client.get(Uri.parse('$baseUrl/api/$resource'));
    _check(response);
    final data = jsonDecode(response.body) as List;
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> get(String resource, int id) async {
    final response = await _client.get(Uri.parse('$baseUrl/api/$resource/$id'));
    _check(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> create(String resource, Map<String, dynamic> data) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/api/$resource'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode(data),
    );
    _check(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> update(String resource, int id, Map<String, dynamic> data) async {
    final response = await _client.put(
      Uri.parse('$baseUrl/api/$resource/$id'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode(data),
    );
    _check(response);
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> delete(String resource, int id) async {
    final response = await _client.delete(Uri.parse('$baseUrl/api/$resource/$id'));
    _check(response);
  }

  void _check(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    var message = 'Erro HTTP ${response.statusCode}';
    try {
      message = (jsonDecode(response.body) as Map<String, dynamic>)['error']?.toString() ?? message;
    } catch (_) {}
    throw Exception(message);
  }

  void close() => _client.close();
}
