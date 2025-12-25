import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:emadrasah2_app/models/guru.dart';
import 'package:emadrasah2_app/providers/guru_provider.dart';
import 'package:emadrasah2_app/services/api_guru_service.dart';

class GuruFormPage extends StatefulWidget {
  final Guru? guru;
  const GuruFormPage({super.key, this.guru});

  @override
  State<GuruFormPage> createState() => _GuruFormPageState();
}

class _GuruFormPageState extends State<GuruFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaC = TextEditingController();
  final _nipC = TextEditingController();
  final _noHpC = TextEditingController();
  final _mapelC = TextEditingController();

  bool _saving = false;
  File? _pickedFoto;

  @override
  void initState() {
    super.initState();
    if (widget.guru != null) {
      _namaC.text = widget.guru!.nama;
      _nipC.text = widget.guru!.nip;
      _noHpC.text = widget.guru!.noHp;
      _mapelC.text = widget.guru!.mapel;
    }
  }

  @override
  void dispose() {
    _namaC.dispose();
    _nipC.dispose();
    _noHpC.dispose();
    _mapelC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.guru != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Ubah Guru" : "Tambah Guru")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // FOTO PICKER
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    child: _pickedFoto != null
                        ? ClipOval(
                            child: Image.file(
                              _pickedFoto!,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon(Icons.person),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : _pickFoto,
                      icon: const Icon(Icons.photo),
                      label: Text(
                        _pickedFoto == null ? "Pilih Foto" : "Ganti Foto",
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _namaC,
                decoration: const InputDecoration(labelText: "Nama"),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Nama wajib diisi" : null,
              ),
              TextFormField(
                controller: _nipC,
                decoration: const InputDecoration(labelText: "NIP"),
              ),
              TextFormField(
                controller: _noHpC,
                decoration: const InputDecoration(labelText: "No HP"),
                keyboardType: TextInputType.phone,
              ),
              TextFormField(
                controller: _mapelC,
                decoration: const InputDecoration(labelText: "Mata Pelajaran"),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEdit ? "Simpan Perubahan" : "Simpan"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickFoto() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (x == null) return;
    setState(() => _pickedFoto = File(x.path));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final provider = context.read<GuruProvider>();
    final api = ApiGuruService();
    final isEdit = widget.guru != null;

    try {
      if (!isEdit) {
        // ✅ CREATE dulu biar dapat id_guru
        final String? newId = await provider.addGuru(
          Guru(
            id: '',
            nama: _namaC.text.trim(),
            nip: _nipC.text.trim(),
            mapel: _mapelC.text.trim(),
            noHp: _noHpC.text.trim(),
            foto: '',
          ),
        );

        if (newId == null) {
          throw Exception(provider.errorMessage ?? "Gagal menyimpan data");
        }

        // ✅ kalau pilih foto, upload setelah dapat id
        if (_pickedFoto != null) {
          final fotoPath = await api.uploadFotoGuru(
            idGuru: newId,
            file: _pickedFoto!,
          );

          if (fotoPath == null) {
            throw Exception("Upload foto gagal");
          }

          // simpan path foto ke DB
          final ok = await provider.updateGuru(
            Guru(
              id: newId,
              nama: _namaC.text.trim(),
              nip: _nipC.text.trim(),
              mapel: _mapelC.text.trim(),
              noHp: _noHpC.text.trim(),
              foto: fotoPath,
            ),
          );

          if (!ok) {
            throw Exception(provider.errorMessage ?? "Gagal update foto");
          }
        }
      } else {
        // ✅ UPDATE data
        final ok = await provider.updateGuru(
          Guru(
            id: widget.guru!.id,
            nama: _namaC.text.trim(),
            nip: _nipC.text.trim(),
            mapel: _mapelC.text.trim(),
            noHp: _noHpC.text.trim(),
            foto: widget.guru?.foto, // biar tidak hilang kalau tidak upload
          ),
        );

        if (!ok) {
          throw Exception(provider.errorMessage ?? "Gagal update data");
        }

        // ✅ kalau pilih foto baru, upload + update foto
        if (_pickedFoto != null) {
          final fotoPath = await api.uploadFotoGuru(
            idGuru: widget.guru!.id,
            file: _pickedFoto!,
          );

          if (fotoPath == null) throw Exception("Upload foto gagal");

          final ok2 = await provider.updateGuru(
            Guru(
              id: widget.guru!.id,
              nama: _namaC.text.trim(),
              nip: _nipC.text.trim(),
              mapel: _mapelC.text.trim(),
              noHp: _noHpC.text.trim(),
              foto: fotoPath,
            ),
          );

          if (!ok2) {
            throw Exception(provider.errorMessage ?? "Gagal update foto");
          }
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Data guru tersimpan")),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ $e")),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
