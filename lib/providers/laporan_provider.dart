import 'package:flutter/material.dart';
import '../models/laporan.dart';
import '../services/api_laporan_service.dart';

class LaporanProvider extends ChangeNotifier {
  final ApiLaporanService _service = ApiLaporanService();

  List<Laporan> _list = [];
  bool _loading = false;

  List<Laporan> get list => _list;
  bool get loading => _loading;

  Future<void> fetchLaporan() async {
    _loading = true;
    notifyListeners();

    _list = await _service.getAllLaporan();

    _loading = false;
    notifyListeners();
  }

  Future<bool> addLaporan(Laporan l) async {
    final success = await _service.createLaporan(l);
    if (success) await fetchLaporan();
    return success;
  }

  Future<bool> updateLaporan(Laporan l) async {
    final success = await _service.updateLaporan(l);
    if (success) await fetchLaporan();
    return success;
  }

  Future<bool> deleteLaporan(String id) async {
    final success = await _service.deleteLaporan(id);
    if (success) {
      _list.removeWhere((e) => e.id == id);
      notifyListeners();
    }
    return success;
  }
}
