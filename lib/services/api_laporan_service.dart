import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/laporan.dart';

class ApiLaporanService {
  Future<List<Laporan>> getAllLaporan() async {
    final url = Uri.parse("${AppConfig.baseUrl}/laporan_read.php");
    final response = await http.get(url);

    final List data = jsonDecode(response.body);
    return data.map((e) => Laporan.fromJson(e)).toList();
  }

  Future<bool> createLaporan(Laporan l) async {
    final url = Uri.parse("${AppConfig.baseUrl}/laporan_create.php");
    final response = await http.post(url, body: {
      "bulan": l.bulan,
      "judul": l.judul,
      "isi": l.isi,
    });

    final data = jsonDecode(response.body);
    return data['success'] == true;
  }

  Future<bool> updateLaporan(Laporan l) async {
    final url = Uri.parse("${AppConfig.baseUrl}/laporan_update.php");
    final response = await http.post(url, body: {
      "id": l.id,
      "bulan": l.bulan,
      "judul": l.judul,
      "isi": l.isi,
    });

    final data = jsonDecode(response.body);
    return data['success'] == true;
  }

  Future<bool> deleteLaporan(String id) async {
    final url = Uri.parse("${AppConfig.baseUrl}/laporan_delete.php");
    final response = await http.post(url, body: {"id": id});

    final data = jsonDecode(response.body);
    return data['success'] == true;
  }
}
