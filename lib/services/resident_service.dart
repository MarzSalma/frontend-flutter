import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/resident.dart';
import '../config/api_config.dart';

class ResidentService {
  // Récupérer tous les résidents
  Future<List<Resident>> getAllResidents() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/residents'),
        headers: ApiConfig.getHeaders(),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((json) => Resident.fromJson(json)).toList();
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // Ajouter un nouveau résident
  Future<Resident> addResident(Resident resident) async {
    try {
      final jsonBody = resident.toJson();
      print('🔵 Ajout résident - Données envoyées: $jsonBody');

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/residents'),
        headers: ApiConfig.getHeaders(),
        body: jsonEncode(jsonBody),
      ).timeout(ApiConfig.timeout);

      print('🔵 Status: ${response.statusCode}');
      print('🔵 Response: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Resident.fromJson(jsonDecode(response.body));
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? error['message'] ?? 'Erreur lors de l\'ajout');
      }
    } catch (e) {
      print('🔴 Erreur ajout résident: $e');
      throw Exception('Erreur: $e');
    }
  }

  // Modifier un résident
  Future<Resident> updateResident(int id, Resident resident) async {
    try {
      final jsonBody = resident.toJson();
      print('🔵 Modification résident $id - Données envoyées: $jsonBody');

      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/residents/$id'),
        headers: ApiConfig.getHeaders(),
        body: jsonEncode(jsonBody),
      ).timeout(ApiConfig.timeout);

      print('🔵 Status: ${response.statusCode}');
      print('🔵 Response: ${response.body}');

      if (response.statusCode == 200) {
        return Resident.fromJson(jsonDecode(response.body));
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? error['message'] ?? 'Erreur lors de la modification');
      }
    } catch (e) {
      print('🔴 Erreur modification résident: $e');
      throw Exception('Erreur: $e');
    }
  }

  // Supprimer un résident
  Future<void> deleteResident(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/residents/$id'),
        headers: ApiConfig.getHeaders(),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Erreur lors de la suppression');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // Assigner résident à appartement
  Future<Resident> assignToApartment(int residentId, int appartementId) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/residents/$residentId/appartement/$appartementId'),
        headers: ApiConfig.getHeaders(),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Resident.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Erreur lors de l\'assignation');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // Rechercher résidents
  Future<List<Resident>> searchResidents(String query) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrlResolved}/api/residents/search?q=$query'),
        headers: ApiConfig.getHeaders(),
      ).timeout(ApiConfig.timeout);

      if (response.statusCode == 200) {
        List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((json) => Resident.fromJson(json)).toList();
      } else {
        throw Exception('Erreur lors de la recherche');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // Obtenir résidents par appartement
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
