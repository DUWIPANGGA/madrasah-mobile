import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:emadrasah2_app/providers/jadwal_provider.dart';
import 'jadwal_form_page.dart';

class JadwalListPage extends StatefulWidget {
  const JadwalListPage({super.key});

  @override
  State<JadwalListPage> createState() => _JadwalListPageState();
}

class _JadwalListPageState extends State<JadwalListPage> {
  @override
  void initState() {
    super.initState();
    // ambil data jadwal saat halaman pertama kali dibuka
    Future.microtask(() => context.read<JadwalProvider>().fetchJadwal());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JadwalProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Jadwal Mata Pelajaran"),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.list.isEmpty
              ? const Center(child: Text("Belum ada jadwal"))
              : ListView.builder(
                  itemCount: provider.list.length,
                  itemBuilder: (context, index) {
                    final j = provider.list[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        title: Text("${j.mapel} • ${j.kelas}"),
                        subtitle: Text(
                          "${j.hari} | ${j.jamMulai} - ${j.jamSelesai}\nGuru: ${j.namaGuru}",
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              // buka form untuk edit
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => JadwalFormPage(jadwal: j),
                                ),
                              );
                            } else if (value == 'hapus') {
                              // konfirmasi hapus
                              final ok = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text("Hapus Jadwal"),
                                      content: Text(
                                          "Hapus jadwal ${j.mapel} (${j.kelas}) pada ${j.hari}?"),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text("Batal"),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text("Hapus"),
                                        ),
                                      ],
                                    ),
                                  ) ??
                                  false;

                              if (ok) {
                                await provider.deleteJadwal(j.id);
                              }
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text("Ubah"),
                            ),
                            PopupMenuItem(
                              value: 'hapus',
                              child: Text("Hapus"),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // buka form tambah jadwal
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const JadwalFormPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
