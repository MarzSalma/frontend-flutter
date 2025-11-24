import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/appartement.dart';
import '../models/resident.dart';
import '../config/api_config.dart';

class AppartementService {
  // Récupérer tous les appartements
  Future<List<Appartement>> getAllAppartements() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/appartements'),
        headers: ApiConfig.getHeaders(),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((json) => Appartement.fromJson(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // Obtenir les appartements libres
  Future<List<Appartement>> getAvailableAppartements() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/appartements/libres'),
        headers: ApiConfig.getHeaders(),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((json) => Appartement.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // Obtenir les appartements occupés
  Future<List<Appartement>> getOccupiedAppartements() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/appartements/occupes'),
        headers: ApiConfig.getHeaders(),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((json) => Appartement.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // Créer un appartement
  Future<Appartement> createAppartement(Appartement appartement) async {
    try {
      final jsonBody = appartement.toJson();
      print('🔵 Envoi données: $jsonBody'); // Debug

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/appartements'),
        headers: ApiConfig.getHeaders(),
        body: jsonEncode(jsonBody),
      ).timeout(ApiConfig.timeout);

      print('🔵 Status: ${response.statusCode}'); // Debug
      print('🔵 Response: ${response.body}'); // Debug

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Appartement.fromJson(jsonDecode(response.body));
      } else if (response.statusCode >= 400) {
        // Erreur backend
        try {
          final error = jsonDecode(response.body);
          throw Exception(error['error'] ?? error['message'] ?? 'Erreur ${response.statusCode}');
        } catch (_) {
          throw Exception('Erreur ${response.statusCode}: ${response.body}');
        }
      } else {
        throw Exception('Erreur inattendue: ${response.statusCode}');
      }
    } catch (e) {
      print('🔴 Erreur création: $e'); // Debug
      throw Exception('Erreur: $e');
    }
  }

  // Modifier un appartement
  Future<Appartement> updateAppartement(int id, Appartement appartement) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/appartements/$id'),
        headers: ApiConfig.getHeaders(),
        body: jsonEncode(appartement.toJson()),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        return Appartement.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Erreur lors de la modification');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // Supprimer un appartement
  Future<void> deleteAppartement(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/appartements/$id'),
        headers: ApiConfig.getHeaders(),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Erreur lors de la suppression');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // Obtenir les résidents d'un appartement
  Future<List<Resident>> getResidentsByAppartement(int appartementId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/appartements/$appartementId/residents'),
        headers: ApiConfig.getHeaders(),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((json) => Resident.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors du chargement');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }
}
