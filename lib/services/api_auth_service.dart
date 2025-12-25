import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class AuthApiService {
  Future<Map<String, dynamic>> login(String username, String password) async {
    final url = Uri.parse("${AppConfig.baseUrl}/login.php");

    final response = await http.post(url, body: {
      "username": username,
      "password": password,
    });

    try {
      return jsonDecode(response.body);
    } catch (_) {
      return {"success": false, "message": "Kesalahan server"};
    }
  }
}
