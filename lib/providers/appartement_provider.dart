// providers/appartement_provider.dart
import 'package:flutter/material.dart';
import '../models/appartement.dart';
import '../services/appartement_service.dart';

class AppartementProvider with ChangeNotifier {
  final AppartementService _service = AppartementService();

  List<Appartement> _appartements = [];
  Appartement? _selectedAppartement;
  bool _isLoading = false;
  String? _errorMessage;

  List<Appartement> get appartements => _appartements;
  Appartement? get selectedAppartement => _selectedAppartement;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Appartement> get availableAppartements =>
      _appartements.where((a) => a.isLibre).toList();

  List<Appartement> get occupiedAppartements =>
      _appartements.where((a) => a.isOccupe).toList();

  Future<void> loadAppartements() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _appartements = await _service.getAllAppartements();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addAppartement(Appartement appartement) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final newAppartement = await _service.createAppartement(appartement);
      _appartements.add(newAppartement);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAppartement(int id, Appartement appartement) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final updated = await _service.updateAppartement(id, appartement);
      final index = _appartements.indexWhere((a) => a.id == id);
      if (index != -1) {
        _appartements[index] = updated;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAppartement(int id) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _service.deleteAppartement(id);
      _appartements.removeWhere((a) => a.id == id);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void setSelectedAppartement(Appartement? appartement) {
    _selectedAppartement = appartement;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

