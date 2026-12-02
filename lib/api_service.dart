import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static Future<void> sendToken(String token) async {
    final url = Uri.parse("http://10.0.2.2:3000/signup");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"token": token}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Server error");
    }
  }
}