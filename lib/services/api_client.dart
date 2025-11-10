import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

final String baseUrl = kIsWeb
    ? 'http://localhost:3001'   // Flutter Web (Chrome)
    : 'http://10.0.2.2:3001';   // Emulador Android

class ApiClient {
  final _headers = const {'Content-Type': 'application/json'};

  Future<dynamic> get(String path) async {
    final res = await http.get(Uri.parse('$baseUrl$path'), headers: _headers);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body);
    }
    throw Exception('GET $path → ${res.statusCode}: ${res.body}');
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: _headers,
      body: jsonEncode(body),
    );
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body);
    }
    throw Exception('POST $path → ${res.statusCode}: ${res.body}');
  }
}

