// providers/resident_provider.dart
import 'package:flutter/material.dart';
import '../models/resident.dart';
import '../services/resident_service.dart';

class ResidentProvider with ChangeNotifier {
  final ResidentService _service = ResidentService();

  List<Resident> _residents = [];
  Resident? _selectedResident;
  bool _isLoading = false;
  String? _errorMessage;

  List<Resident> get residents => _residents;
  Resident? get selectedResident => _selectedResident;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadResidents() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _residents = await _service.getAllResidents();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addResident(Resident resident) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final newResident = await _service.addResident(resident);
      _residents.add(newResident);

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

  Future<bool> updateResident(int id, Resident resident) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final updated = await _service.updateResident(id, resident);
      final index = _residents.indexWhere((r) => r.id == id);
      if (index != -1) {
        _residents[index] = updated;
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

  Future<bool> deleteResident(int id) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _service.deleteResident(id);
      _residents.removeWhere((r) => r.id == id);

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

  Future<bool> assignToApartment(int residentId, int appartementId) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final updated = await _service.assignToApartment(residentId, appartementId);
      final index = _residents.indexWhere((r) => r.id == residentId);
      if (index != -1) {
        _residents[index] = updated;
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

  void setSelectedResident(Resident? resident) {
    _selectedResident = resident;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

