import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:emadrasah2_app/models/santri.dart';
import 'package:emadrasah2_app/providers/santri_provider.dart';

class SantriFormPage extends StatefulWidget {
  final Santri? santri;

  const SantriFormPage({super.key, this.santri});

  @override
  State<SantriFormPage> createState() => _SantriFormPageState();
}

class _SantriFormPageState extends State<SantriFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _namaC = TextEditingController();
  final _nisC = TextEditingController();
  final _kelasC = TextEditingController();
  final _alamatC = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.santri != null) {
      _namaC.text = widget.santri!.nama;
      _nisC.text = widget.santri!.nis;
      _kelasC.text = widget.santri!.kelas;
      _alamatC.text = widget.santri!.alamat;
    }
  }

  @override
  void dispose() {
    _namaC.dispose();
    _nisC.dispose();
    _kelasC.dispose();
    _alamatC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.santri != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Ubah Santri" : "Tambah Santri"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _namaC,
                decoration: const InputDecoration(labelText: "Nama Santri"),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Nama wajib diisi" : null,
              ),
              TextFormField(
                controller: _nisC,
                decoration: const InputDecoration(labelText: "NIS"),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "NIS wajib diisi" : null,
              ),
              TextFormField(
                controller: _kelasC,
                decoration: const InputDecoration(labelText: "Kelas"),
              ),
              TextFormField(
                controller: _alamatC,
                decoration: const InputDecoration(labelText: "Alamat"),
                maxLines: 3,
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

    final provider = context.read<SantriProvider>();

    final s = Santri(
      id: widget.santri?.id ?? '', // kalau create, kosong dulu
      nama: _namaC.text.trim(),
      nis: _nisC.text.trim(),
      kelas: _kelasC.text.trim(),
      alamat: _alamatC.text.trim(),
    );

    final success = widget.santri == null
        ? await provider.addSantri(s)
        : await provider.updateSantri(s);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? "Data santri tersimpan" : "Gagal menyimpan data"),
      ),
    );

    if (success) Navigator.pop(context);
  }
}
