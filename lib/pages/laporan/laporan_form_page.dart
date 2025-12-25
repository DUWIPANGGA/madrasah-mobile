import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:emadrasah2_app/models/laporan.dart';
import 'package:emadrasah2_app/providers/laporan_provider.dart';

class LaporanFormPage extends StatefulWidget {
  final Laporan? laporan;

  const LaporanFormPage({super.key, this.laporan});

  @override
  State<LaporanFormPage> createState() => _LaporanFormPageState();
}

class _LaporanFormPageState extends State<LaporanFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _bulanC = TextEditingController();
  final _judulC = TextEditingController();
  final _isiC = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.laporan != null) {
      _bulanC.text = widget.laporan!.bulan;
      _judulC.text = widget.laporan!.judul;
      _isiC.text = widget.laporan!.isi;
    }
  }

  @override
  void dispose() {
    _bulanC.dispose();
    _judulC.dispose();
    _isiC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.laporan != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Ubah Laporan" : "Tambah Laporan"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _bulanC,
                decoration:
                    const InputDecoration(labelText: "Bulan (contoh: Januari 2025)"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Bulan wajib diisi" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _judulC,
                decoration: const InputDecoration(labelText: "Judul"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Judul wajib diisi" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _isiC,
                decoration: const InputDecoration(labelText: "Isi Laporan"),
                maxLines: 6,
                validator: (v) =>
                    v == null || v.isEmpty ? "Isi laporan wajib diisi" : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(isEdit ? "Simpan Perubahan" : "Simpan"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<LaporanProvider>();

    final l = Laporan(
      id: widget.laporan?.id ?? '',
      bulan: _bulanC.text,
      judul: _judulC.text,
      isi: _isiC.text,
      createdAt: widget.laporan?.createdAt ?? '',
    );

    bool success;
    if (widget.laporan == null) {
      success = await provider.addLaporan(l);
    } else {
      success = await provider.updateLaporan(l);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? "Laporan tersimpan" : "Gagal menyimpan")),
    );

    if (success) Navigator.pop(context);
  }
}
