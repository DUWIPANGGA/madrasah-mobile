import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/santri.dart';

class ApiSantriService {
  Future<List<Santri>> getAllSantri() async {
    final url = Uri.parse("${AppConfig.baseUrl}/santri_read.php");
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("Gagal ambil data santri (${response.statusCode})");
    }

    final decoded = jsonDecode(response.body);

    // kalau API kamu balikin objek, misal: {"success":true,"data":[...]}
    final List data = decoded is List ? decoded : (decoded['data'] ?? []);

    return data.map((e) => Santri.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<bool> createSantri(Santri s) async {
    final url = Uri.parse("${AppConfig.baseUrl}/santri_create.php");
    final response = await http.post(url, body: {
      "nama_santri": s.nama, // atau "nama" kalau API kamu pakai itu
      "nis": s.nis,
      "kelas": s.kelas,
      "alamat": s.alamat,
    });

    if (response.statusCode != 200) return false;

    final data = jsonDecode(response.body);
    return data is Map && data['success'] == true;
  }

  Future<bool> updateSantri(Santri s) async {
    final url = Uri.parse("${AppConfig.baseUrl}/santri_update.php");
    final response = await http.post(url, body: {
      "id_santri": s.id, // atau "id"
      "nama_santri": s.nama, // atau "nama"
      "nis": s.nis,
      "kelas": s.kelas,
      "alamat": s.alamat,
    });

    if (response.statusCode != 200) return false;

    final data = jsonDecode(response.body);
    return data is Map && data['success'] == true;
  }

  Future<bool> deleteSantri(String id) async {
    final url = Uri.parse("${AppConfig.baseUrl}/santri_delete.php");
    final response = await http.post(url, body: {"id_santri": id}); // atau "id"

    if (response.statusCode != 200) return false;

    final data = jsonDecode(response.body);
    return data is Map && data['success'] == true;
  }
}
