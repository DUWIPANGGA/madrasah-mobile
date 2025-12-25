import 'package:flutter/foundation.dart';
import '../models/absensi.dart';
import '../services/api_absensi_service.dart';

class AbsensiProvider extends ChangeNotifier {
  final ApiAbsensiService _service = ApiAbsensiService();

  List<Absensi> _list = [];
  bool _loading = false;
  String? _error;

  List<Absensi> get list => _list;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchAbsensi() async {
    if (_loading) return; // ✅ cegah double call
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _service.getAllAbsensi();
      _list = data;
    } catch (e) {
      _error = e.toString();
      debugPrint("fetchAbsensi error: $e");
      // optional: kosongin list biar UI ga nyangkut data lama
      // _list = [];
    } finally {
      _loading = false; // ✅ PASTI mati walau error
      notifyListeners();
    }
  }

  Future<bool> addAbsensi(Absensi a) async {
    try {
      final success = await _service.createAbsensi(a);
      if (success) await fetchAbsensi();
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAbsensi(Absensi a) async {
    try {
      final success = await _service.updateAbsensi(a);
      if (success) await fetchAbsensi();
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAbsensi(String id) async {
    try {
      final success = await _service.deleteAbsensi(id);
      if (success) {
        _list.removeWhere((e) => e.id == id);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
