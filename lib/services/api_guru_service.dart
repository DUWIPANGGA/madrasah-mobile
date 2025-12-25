import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/guru.dart';

class ApiGuruService {
  // ================= READ =================
  Future<List<Guru>> getAllGuru() async {
    final url = Uri.parse("${AppConfig.baseUrl}/guru_read.php");
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception("HTTP ${response.statusCode}: gagal ambil data guru");
    }

    final decoded = jsonDecode(response.body);

    final List list =
        decoded is List ? decoded : (decoded['data'] ?? []) as List;

    return list.map((e) => Guru.fromJson(e)).toList();
  }

  // ================= CREATE (RETURN id_guru) =================
  Future<String?> createGuru(Guru guru) async {
    final url = Uri.parse("${AppConfig.baseUrl}/guru_create.php");
    final response = await http.post(url, body: {
      "nama_guru": guru.nama,
      "nip": guru.nip,
      "mapel": guru.mapel,
      "no_hp": guru.noHp,
      "foto": guru.foto ?? "",
    });

    if (response.statusCode != 200) {
      throw Exception("HTTP ${response.statusCode}: ${response.body}");
    }

    final body = response.body.trim();
    final data = jsonDecode(body);

    if (data is Map && data['success'] == true) {
      final id = (data['id_guru'] ?? '').toString();
      return id.isEmpty ? null : id;
    }

    throw Exception(data is Map ? data['message'] : body);
  }

  // ================= UPDATE =================
  Future<bool> updateGuru(Guru guru) async {
    final url = Uri.parse("${AppConfig.baseUrl}/guru_create.php");
    final response = await http.post(url, body: {
      "id_guru": guru.id,
      "nama_guru": guru.nama,
      "nip": guru.nip,
      "mapel": guru.mapel,
      "no_hp": guru.noHp,
      "foto": guru.foto ?? "",
    });

    if (response.statusCode != 200) {
      throw Exception("HTTP ${response.statusCode}: ${response.body}");
    }

    final data = jsonDecode(response.body);
    return data is Map && data['success'] == true;
  }

  // ================= DELETE =================
  Future<bool> deleteGuru(String idGuru) async {
    final url = Uri.parse("${AppConfig.baseUrl}/guru_delete.php");
    final response = await http.post(url, body: {"id_guru": idGuru});

    if (response.statusCode != 200) {
      throw Exception("HTTP ${response.statusCode}: ${response.body}");
    }

    final data = jsonDecode(response.body);
    return data is Map && data['success'] == true;
  }

  // ================= UPLOAD FOTO =================
  Future<String?> uploadFotoGuru({
    required String idGuru,
    required File file,
  }) async {
    final uri = Uri.parse("${AppConfig.baseUrl}/guru_upload_foto.php");

    final request = http.MultipartRequest("POST", uri)
      ..fields['id_guru'] = idGuru
      ..files.add(await http.MultipartFile.fromPath('foto', file.path));

    final streamed = await request.send();
    final resp = await http.Response.fromStream(streamed);

    if (resp.statusCode != 200) {
      throw Exception("HTTP ${resp.statusCode}: ${resp.body}");
    }

    final data = jsonDecode(resp.body);
    if (data is Map && data['success'] == true) {
      final foto = (data['foto'] ?? '').toString();
      return foto.isEmpty ? null : foto;
    }

    throw Exception(data is Map ? data['message'] : resp.body);
  }
}
