import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:emadrasah2_app/providers/laporan_provider.dart';
import 'laporan_form_page.dart';

class LaporanListPage extends StatefulWidget {
  const LaporanListPage({super.key});

  @override
  State<LaporanListPage> createState() => _LaporanListPageState();
}

class _LaporanListPageState extends State<LaporanListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<LaporanProvider>().fetchLaporan());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LaporanProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Bulanan"),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.list.isEmpty
              ? const Center(child: Text("Belum ada laporan"))
              : ListView.builder(
                  itemCount: provider.list.length,
                  itemBuilder: (context, index) {
                    final l = provider.list[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(l.judul),
                        subtitle: Text("Bulan: ${l.bulan}\n${l.isi}"),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LaporanFormPage(laporan: l),
                                ),
                              );
                            } else if (value == 'hapus') {
                              final ok = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text("Hapus Laporan"),
                                      content: Text(
                                          "Yakin ingin menghapus laporan \"${l.judul}\"?"),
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
                                await provider.deleteLaporan(l.id);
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
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LaporanFormPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
