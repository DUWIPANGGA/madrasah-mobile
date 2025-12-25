import 'package:flutter/material.dart';
import 'package:emadrasah2_app/models/jadwal.dart';
import 'package:emadrasah2_app/services/api_jadwal_service.dart';

class JadwalProvider extends ChangeNotifier {
  final ApiJadwalService _service = ApiJadwalService();

  List<Jadwal> _list = [];
  bool _loading = false;

  List<Jadwal> get list => _list;
  bool get loading => _loading;

  // Ambil semua jadwal dari API
  Future<void> fetchJadwal() async {
    _loading = true;
    notifyListeners();

    try {
      _list = await _service.getAllJadwal();
    } catch (e) {
      // kalau mau, bisa print error di debug
      // debugPrint("Error fetchJadwal: $e");
    }

    _loading = false;
    notifyListeners();
  }

  // Tambah jadwal
  Future<bool> addJadwal(Jadwal j) async {
    final success = await _service.createJadwal(j);
    if (success) {
      await fetchJadwal(); // refresh list
    }
    return success;
  }

  // Update jadwal
  Future<bool> updateJadwal(Jadwal j) async {
    final success = await _service.updateJadwal(j);
    if (success) {
      await fetchJadwal();
    }
    return success;
  }

  // Hapus jadwal
  Future<bool> deleteJadwal(String id) async {
    final success = await _service.deleteJadwal(id);
    if (success) {
      _list.removeWhere((e) => e.id == id);
      notifyListeners();
    }
    return success;
  }
}
