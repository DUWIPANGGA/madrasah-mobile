import 'package:flutter/material.dart';
import '../models/santri.dart';
import '../services/api_santri_service.dart';

class SantriProvider extends ChangeNotifier {
  final ApiSantriService _service = ApiSantriService();

  List<Santri> _listSantri = [];
  bool _loading = false;
  String? _errorMessage;

  List<Santri> get listSantri => _listSantri;
  bool get loading => _loading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchSantri() async {
    _loading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _listSantri = await _service.getAllSantri();
    } catch (e) {
      _errorMessage = e.toString();
      _listSantri = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> addSantri(Santri s) async {
    try {
      final success = await _service.createSantri(s);
      if (success) await fetchSantri();
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSantri(Santri s) async {
    try {
      final success = await _service.updateSantri(s);
      if (success) await fetchSantri();
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSantri(String id) async {
    try {
      final success = await _service.deleteSantri(id);
      if (success) {
        _listSantri.removeWhere((e) => e.id == id);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
