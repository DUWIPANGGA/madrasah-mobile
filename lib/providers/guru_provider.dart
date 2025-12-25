  import 'package:flutter/foundation.dart';
  import '../models/guru.dart';
  import '../services/api_guru_service.dart';

  class GuruProvider extends ChangeNotifier {
    final ApiGuruService _service = ApiGuruService();

    List<Guru> _listGuru = [];
    bool _loading = false;
    String? _errorMessage;

    List<Guru> get listGuru => _listGuru;
    bool get loading => _loading;
    String? get errorMessage => _errorMessage;

    Future<void> fetchGuru() async {
      _loading = true;
      _errorMessage = null;
      notifyListeners();

      try {
        _listGuru = await _service.getAllGuru();
      } catch (e) {
        _errorMessage = e.toString();
        _listGuru = [];
        debugPrint("fetchGuru error: $e");
      } finally {
        _loading = false;
        notifyListeners();
      }
    }

    // ✅ RETURN id_guru supaya bisa dipakai upload foto setelah create
    Future<String?> addGuru(Guru guru) async {
      _errorMessage = null;
      notifyListeners();

      try {
        final id = await _service.createGuru(guru);
        if (id != null) await fetchGuru();
        return id;
      } catch (e) {
        _errorMessage = e.toString();
        notifyListeners();
        debugPrint("addGuru error: $e");
        return null;
      }
    }

    Future<bool> updateGuru(Guru guru) async {
      _errorMessage = null;
      notifyListeners();

      try {
        final success = await _service.updateGuru(guru);
        if (success) await fetchGuru();
        return success;
      } catch (e) {
        _errorMessage = e.toString();
        notifyListeners();
        debugPrint("updateGuru error: $e");
        return false;
      }
    }

    Future<bool> deleteGuru(String id) async {
      _errorMessage = null;
      notifyListeners();

      try {
        final success = await _service.deleteGuru(id);
        if (success) {
          _listGuru.removeWhere((g) => g.id == id);
          notifyListeners();
        }
        return success;
      } catch (e) {
        _errorMessage = e.toString();
        notifyListeners();
        debugPrint("deleteGuru error: $e");
        return false;
      }
    }
  }
