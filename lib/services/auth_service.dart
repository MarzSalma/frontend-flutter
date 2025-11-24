import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import '../models/user.dart';
import '../config/api_config.dart';

class AuthService {
  // Connexion: /api/auth/login -> { message, user }
  Future<User> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(ApiConfig.timeout, onTimeout: () {
        throw Exception('Timeout: Le serveur met trop de temps à répondre. Vérifiez que le backend est démarré sur http://localhost:8081');
      });

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return User.fromJson(data['user'] as Map<String, dynamic>);
      } else {
        throw Exception(data['error'] ?? data['message'] ?? 'Identifiants incorrects');
      }
    } on SocketException catch (e) {
      throw Exception('Erreur réseau: Impossible de se connecter à ${ApiConfig.baseUrlResolved}. $e');
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  // Inscription: /api/auth/signup -> { message, user }
  Future<User> register(String username, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'email': email,
        }),
      ).timeout(ApiConfig.timeout, onTimeout: () {
        throw Exception('Timeout: Le serveur met trop de temps à répondre');
      });

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 || response.statusCode == 200) {
        return User.fromJson(data['user'] as Map<String, dynamic>);
      } else {
        throw Exception(data['error'] ?? data['message'] ?? 'Erreur lors de l\'inscription');
      }
    } on SocketException catch (e) {
      throw Exception('Erreur réseau: Impossible de se connecter. $e');
    } catch (e) {
      throw Exception('Erreur d\'inscription: $e');
    }
  }
}
