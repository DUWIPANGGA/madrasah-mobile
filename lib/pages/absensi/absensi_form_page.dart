import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:emadrasah2_app/models/absensi.dart';
import 'package:emadrasah2_app/models/guru.dart';
import 'package:emadrasah2_app/providers/absensi_provider.dart';
import 'package:emadrasah2_app/providers/guru_provider.dart';

class AbsensiFormPage extends StatefulWidget {
  final Absensi? absensi;

  const AbsensiFormPage({super.key, this.absensi});

  @override
  State<AbsensiFormPage> createState() => _AbsensiFormPageState();
}

class _AbsensiFormPageState extends State<AbsensiFormPage> {
  final _formKey = GlobalKey<FormState>();

  Guru? _selectedGuru;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _status = 'Hadir';
  final _noteC = TextEditingController();

  @override
  void initState() {
    super.initState();

    final guruProvider = context.read<GuruProvider>();
    if (guruProvider.listGuru.isEmpty) {
      guruProvider.fetchGuru();
    }

    if (widget.absensi != null) {
      // mode edit → isi nilai lama
      _noteC.text = widget.absensi!.note;
      _status = widget.absensi!.status;

      // parsing tanggal (yyyy-mm-dd)
      try {
        _selectedDate = DateTime.parse(widget.absensi!.tanggal);
      } catch (_) {}

      // parsing waktu (HH:mm)
      if (widget.absensi!.waktu.isNotEmpty &&
          widget.absensi!.waktu.contains(":")) {
        final parts = widget.absensi!.waktu.split(":");
        final h = int.tryParse(parts[0]) ?? 0;
        final m = int.tryParse(parts[1]) ?? 0;
        _selectedTime = TimeOfDay(hour: h, minute: m);
      }

      // pilih guru berdasar guru_id
      Future.microtask(() {
        final list = guruProvider.listGuru;
        final found =
            list.where((g) => g.id == widget.absensi!.guruId).toList();
        if (found.isNotEmpty) {
          setState(() => _selectedGuru = found.first);
        }
      });
    }
  }

  @override
  void dispose() {
    _noteC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.absensi != null;
    final guruProvider = context.watch<GuruProvider>();
    final listGuru = guruProvider.listGuru;

    String tanggalLabel =
        "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";
    String waktuLabel =
        "${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}";

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Ubah Absensi" : "Tambah Absensi"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Dropdown Guru
              DropdownButtonFormField<Guru>(
                value: _selectedGuru,
                decoration: const InputDecoration(labelText: "Guru"),
                items: listGuru
                    .map(
                      (g) =>
                          DropdownMenuItem(value: g, child: Text(g.nama)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _selectedGuru = value),
                validator: (v) =>
                    v == null ? "Guru wajib dipilih" : null,
              ),
              const SizedBox(height: 16),

              // Tanggal
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: "Tanggal"),
                  child: Text(tanggalLabel),
                ),
              ),
              const SizedBox(height: 16),

              // Waktu
              InkWell(
                onTap: _pickTime,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: "Waktu"),
                  child: Text(waktuLabel),
                ),
              ),
              const SizedBox(height: 16),

              // Status
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: "Status"),
                items: const [
                  DropdownMenuItem(value: 'Hadir', child: Text('Hadir')),
                  DropdownMenuItem(value: 'Izin', child: Text('Izin')),
                  DropdownMenuItem(value: 'Sakit', child: Text('Sakit')),
                  DropdownMenuItem(value: 'Alpha', child: Text('Alpha')),
                ],
                onChanged: (value) =>
                    setState(() => _status = value ?? 'Hadir'),
              ),
              const SizedBox(height: 16),

              // Note / Catatan
              TextFormField(
                controller: _noteC,
                decoration:
                    const InputDecoration(labelText: "Catatan / Keterangan"),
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

  Future<void> _pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (result != null) {
      setState(() => _selectedDate = result);
    }
  }

  Future<void> _pickTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (result != null) {
      setState(() => _selectedTime = result);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGuru == null) return;

    final provider = context.read<AbsensiProvider>();

    final tanggalStr =
        "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";
    final waktuStr =
        "${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}";

    final a = Absensi(
      id: widget.absensi?.id ?? '',
      guruId: _selectedGuru!.id,
      namaGuru: _selectedGuru!.nama,
      tanggal: tanggalStr,
      waktu: waktuStr,
      status: _status,
      note: _noteC.text,
    );

    bool success;
    if (widget.absensi == null) {
      success = await provider.addAbsensi(a);
    } else {
      success = await provider.updateAbsensi(a);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(success ? "Data absensi tersimpan" : "Gagal menyimpan data"),
      ),
    );

    if (success) Navigator.pop(context);
  }
}
