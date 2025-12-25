import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:emadrasah2_app/models/guru.dart';
import 'package:emadrasah2_app/services/api_guru_service.dart';
import '/config.dart';

class GuruDetailPage extends StatefulWidget {
  final Guru guru;
  const GuruDetailPage({super.key, required this.guru});

  @override
  State<GuruDetailPage> createState() => _GuruDetailPageState();
}

class _GuruDetailPageState extends State<GuruDetailPage> {
  final _picker = ImagePicker();
  final _service = ApiGuruService();

  bool _uploading = false;
  String? _fotoPath;

  @override
  void initState() {
    super.initState();
    _fotoPath = widget.guru.foto;
  }

  String? get _fotoUrl {
    if (_fotoPath == null || _fotoPath!.isEmpty) return null;
    return "${AppConfig.baseUrl}/${_fotoPath!}";
  }

  Future<void> _pickAndUpload() async {
    final xfile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (xfile == null) return;

    setState(() => _uploading = true);
    try {
      // ⬇️ pastikan nama parameter sesuai service kamu
      final path = await _service.uploadFotoGuru(
        idGuru: widget.guru.id, // ✅ id_guru
        file: File(xfile.path),
      );

      if (!mounted) return;

      if (path != null) {
        setState(() => _fotoPath = path);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Foto berhasil diupload")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Upload gagal")),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.guru;

    return Scaffold(
      appBar: AppBar(title: const Text("Detail Guru")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 52,
                      backgroundImage:
                          _fotoUrl != null ? NetworkImage(_fotoUrl!) : null,
                      child: _fotoUrl == null
                          ? Text(
                              g.nama.isNotEmpty ? g.nama[0].toUpperCase() : "?",
                              style: const TextStyle(fontSize: 32),
                            )
                          : null,
                    ),
                    FloatingActionButton.small(
                      onPressed: _uploading ? null : _pickAndUpload,
                      child: _uploading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.photo),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _item("Nama", g.nama),
              _item("NIP", g.nip),
              _item("Nomor HP", g.noHp), // ✅ no_hp
              _item("Mata Pelajaran", g.mapel),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.grey)),
            Text(value.isNotEmpty ? value : "-"),
          ],
        ),
      );
}
