import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:emadrasah2_app/models/jadwal.dart';
import 'package:emadrasah2_app/models/guru.dart';
import 'package:emadrasah2_app/providers/jadwal_provider.dart';
import 'package:emadrasah2_app/providers/guru_provider.dart';

class JadwalFormPage extends StatefulWidget {
  final Jadwal? jadwal;

  const JadwalFormPage({super.key, this.jadwal});

  @override
  State<JadwalFormPage> createState() => _JadwalFormPageState();
}

class _JadwalFormPageState extends State<JadwalFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _mapelC = TextEditingController();
  final _kelasC = TextEditingController();
  final _jamMulaiC = TextEditingController();
  final _jamSelesaiC = TextEditingController();

  String _hari = "Senin";
  Guru? _selectedGuru;

  @override
  void initState() {
    super.initState();

    final guruProvider = context.read<GuruProvider>();

    // kalau list guru masih kosong, ambil dulu dari API
    if (guruProvider.listGuru.isEmpty) {
      guruProvider.fetchGuru();
    }

    // jika mode edit, isi form dengan data lama
    if (widget.jadwal != null) {
      _hari = widget.jadwal!.hari;
      _mapelC.text = widget.jadwal!.mapel;
      _kelasC.text = widget.jadwal!.kelas;
      _jamMulaiC.text = widget.jadwal!.jamMulai;
      _jamSelesaiC.text = widget.jadwal!.jamSelesai;

      // pilih guru sesuai guru_id
      Future.microtask(() {
        final list = guruProvider.listGuru;
        final found =
            list.where((g) => g.id == widget.jadwal!.guruId).toList();
        if (found.isNotEmpty) {
          setState(() {
            _selectedGuru = found.first;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _mapelC.dispose();
    _kelasC.dispose();
    _jamMulaiC.dispose();
    _jamSelesaiC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.jadwal != null;
    final guruProvider = context.watch<GuruProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Ubah Jadwal" : "Tambah Jadwal"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Hari
              DropdownButtonFormField<String>(
                value: _hari,
                decoration: const InputDecoration(labelText: "Hari"),
                items: const [
                  "Senin",
                  "Selasa",
                  "Rabu",
                  "Kamis",
                  "Jumat",
                  "Sabtu",
                  "Minggu",
                ]
                    .map((h) =>
                        DropdownMenuItem(value: h, child: Text(h)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _hari = value ?? "Senin";
                  });
                },
              ),
              const SizedBox(height: 16),

              // Mapel
              TextFormField(
                controller: _mapelC,
                decoration:
                    const InputDecoration(labelText: "Mata Pelajaran"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Mata pelajaran wajib diisi" : null,
              ),
              const SizedBox(height: 16),

              // Kelas
              TextFormField(
                controller: _kelasC,
                decoration: const InputDecoration(labelText: "Kelas"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Kelas wajib diisi" : null,
              ),
              const SizedBox(height: 16),

              // Jam Mulai
              TextFormField(
                controller: _jamMulaiC,
                decoration: const InputDecoration(
                    labelText: "Jam Mulai (contoh: 08:00)"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Jam mulai wajib diisi" : null,
              ),
              const SizedBox(height: 16),

              // Jam Selesai
              TextFormField(
                controller: _jamSelesaiC,
                decoration: const InputDecoration(
                    labelText: "Jam Selesai (contoh: 09:30)"),
                validator: (v) => v == null || v.isEmpty
                    ? "Jam selesai wajib diisi"
                    : null,
              ),
              const SizedBox(height: 16),

              // Guru Pengajar
              DropdownButtonFormField<Guru>(
                value: _selectedGuru,
                decoration:
                    const InputDecoration(labelText: "Guru Pengajar"),
                items: guruProvider.listGuru
                    .map(
                      (g) => DropdownMenuItem(
                        value: g,
                        child: Text(g.nama),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedGuru = value;
                  });
                },
                validator: (v) =>
                    v == null ? "Guru pengajar harus dipilih" : null,
              ),
              const SizedBox(height: 32),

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
    if (_selectedGuru == null) return;

    final provider = context.read<JadwalProvider>();

    final jadwal = Jadwal(
      id: widget.jadwal?.id ?? '',
      hari: _hari,
      jamMulai: _jamMulaiC.text,
      jamSelesai: _jamSelesaiC.text,
      mapel: _mapelC.text,
      kelas: _kelasC.text,
      guruId: _selectedGuru!.id,
      namaGuru: _selectedGuru!.nama,
    );

    bool success;
    if (widget.jadwal == null) {
      success = await provider.addJadwal(jadwal);
    } else {
      success = await provider.updateJadwal(jadwal);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(success ? "Data jadwal tersimpan" : "Gagal menyimpan data"),
      ),
    );

    if (success) Navigator.pop(context);
  }
}
