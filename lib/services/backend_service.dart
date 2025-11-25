import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mailerx/models/user_model.dart';

class BackendService {
  BackendService._();
  static final BackendService instance = BackendService._();

  // Update this to your deployed backend URL
  static const String _baseUrl = 'http://localhost:4000';

  Future<String> authenticateWithBackend(UserModel user) async {
    final uri = Uri.parse('$_baseUrl/auth/google');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'idToken': user.idToken,
        'email': user.email,
        'name': user.displayName,
        'photoUrl': user.photoUrl,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('Backend auth failed: ${response.body}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['token'] as String;
  }

  Future<Map<String, dynamic>> fetchProfile(String token) async {
    final uri = Uri.parse('$_baseUrl/me');
    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load profile');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> fetchSubscriptions(String token) async {
    final uri = Uri.parse('$_baseUrl/subscriptions');
    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load subscriptions');
    }
    final data = jsonDecode(response.body);
    if (data is List<dynamic>) return data;
    return [];
  }

  Future<void> consumeAIUsage(String token) async {
    final uri = Uri.parse('$_baseUrl/usage/ai');
    final response = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 403) {
      throw Exception('limit_exceeded');
    }
    if (response.statusCode != 200) {
      throw Exception('Usage check failed');
    }
  }
}
