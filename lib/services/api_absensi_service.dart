import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/absensi.dart';

class ApiAbsensiService {
  Future<List<Absensi>> getAllAbsensi() async {
    final url = Uri.parse("${AppConfig.baseUrl}/absensi_read.php");
    final response = await http.get(url);
    final List data = jsonDecode(response.body);
    return data.map((e) => Absensi.fromJson(e)).toList();
  }

  Future<bool> createAbsensi(Absensi a) async {
    final url = Uri.parse("${AppConfig.baseUrl}/absensi_create.php");

    final response = await http.post(url, body: {
      "guru_id": a.guruId,
      "tanggal": a.tanggal,
      "waktu": a.waktu,
      "status": a.status,
      "note": a.note,
    });

    return jsonDecode(response.body)['success'] == true;
  }

  Future<bool> updateAbsensi(Absensi a) async {
    final url = Uri.parse("${AppConfig.baseUrl}/absensi_update.php");

    final response = await http.post(url, body: {
      "id": a.id,
      "guru_id": a.guruId,
      "tanggal": a.tanggal,
      "waktu": a.waktu,
      "status": a.status,
      "note": a.note,
    });

    return jsonDecode(response.body)['success'] == true;
  }

  Future<bool> deleteAbsensi(String id) async {
    final url = Uri.parse("${AppConfig.baseUrl}/absensi_delete.php");

    final response = await http.post(url, body: {
      "id": id,
    });

    return jsonDecode(response.body)['success'] == true;
  }
}
