import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/jadwal.dart';

class ApiJadwalService {
  Future<List<Jadwal>> getAllJadwal() async {
    final url = Uri.parse("${AppConfig.baseUrl}/jadwal_read.php");
    debugPrint("GET Jadwal → $url");

    try {
      final response = await http.get(url);

      debugPrint("STATUS: ${response.statusCode}");
      debugPrint("BODY: ${response.body}");

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Jadwal.fromJson(e)).toList();
      } else {
        throw Exception("Gagal load jadwal");
      }
    } catch (e) {
      debugPrint("ERROR getAllJadwal: $e");
      rethrow;
    }
  }

  Future<bool> createJadwal(Jadwal j) async {
    final url = Uri.parse("${AppConfig.baseUrl}/jadwal_create.php");
    debugPrint("POST Create Jadwal → $url");
    debugPrint("DATA: ${j.toJson()}");

    try {
      final response = await http.post(url, body: {
        "hari": j.hari,
        "jam_mulai": j.jamMulai,
        "jam_selesai": j.jamSelesai,
        "mapel": j.mapel,
        "kelas": j.kelas,
        "guru_id": j.guruId,
      });

      debugPrint("STATUS: ${response.statusCode}");
      debugPrint("BODY: ${response.body}");

      final json = jsonDecode(response.body);
      return json['success'] == true;
    } catch (e) {
      debugPrint("ERROR createJadwal: $e");
      return false;
    }
  }

  Future<bool> updateJadwal(Jadwal j) async {
    final url = Uri.parse("${AppConfig.baseUrl}/jadwal_update.php");
    debugPrint("POST Update Jadwal → $url");
    debugPrint("ID: ${j.id}");

    try {
      final response = await http.post(url, body: {
        "id_jadwal": j.id,
        "hari": j.hari,
        "jam_mulai": j.jamMulai,
        "jam_selesai": j.jamSelesai,
        "mapel": j.mapel,
        "kelas": j.kelas,
        "guru_id": j.guruId,
      });

      debugPrint("STATUS: ${response.statusCode}");
      debugPrint("BODY: ${response.body}");

      final json = jsonDecode(response.body);
      return json['success'] == true;
    } catch (e) {
      debugPrint("ERROR updateJadwal: $e");
      return false;
    }
  }

  Future<bool> deleteJadwal(String id) async {
    final url = Uri.parse("${AppConfig.baseUrl}/jadwal_delete.php");
    debugPrint("POST Delete Jadwal → $url");
    debugPrint("ID: $id");

    try {
      final response = await http.post(url, body: {"id_jadwal": id});

      debugPrint("STATUS: ${response.statusCode}");
      debugPrint("BODY: ${response.body}");

      final json = jsonDecode(response.body);
      return json['success'] == true;
    } catch (e) {
      debugPrint("ERROR deleteJadwal: $e");
      return false;
    }
  }
}
