import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:emadrasah2_app/providers/absensi_provider.dart';
import 'absensi_form_page.dart';

class AbsensiListPage extends StatefulWidget {
  const AbsensiListPage({super.key});

  @override
  State<AbsensiListPage> createState() => _AbsensiListPageState();
}

class _AbsensiListPageState extends State<AbsensiListPage> {
  bool _didFetch = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didFetch) {
      _didFetch = true;
      context.read<AbsensiProvider>().fetchAbsensi();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AbsensiProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Absensi Guru"),
      ),

      body: RefreshIndicator(
        onRefresh: () => context.read<AbsensiProvider>().fetchAbsensi(),
        child: provider.loading
            ? const Center(child: CircularProgressIndicator())
            : provider.list.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 200),
                      Center(child: Text("Belum ada data absensi")),
                    ],
                  )
                : ListView.builder(
                    itemCount: provider.list.length,
                    itemBuilder: (context, index) {
                      final a = provider.list[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(a.namaGuru),
                          subtitle: Text(
                            "${a.tanggal} • ${a.waktu}\n"
                            "Status: ${a.status}\n"
                            "Catatan: ${a.note}",
                          ),
                          isThreeLine: true,

                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'edit') {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AbsensiFormPage(absensi: a),
                                  ),
                                );
                                if (!mounted) return;
                                context
                                    .read<AbsensiProvider>()
                                    .fetchAbsensi();
                              }

                              if (value == 'hapus') {
                                final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title:
                                            const Text("Hapus Absensi"),
                                        content: Text(
                                          "Hapus absensi ${a.namaGuru} "
                                          "tanggal ${a.tanggal}?",
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(
                                                    context, false),
                                            child: const Text("Batal"),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(
                                                    context, true),
                                            child: const Text("Hapus"),
                                          ),
                                        ],
                                      ),
                                    ) ??
                                    false;

                                if (ok) {
                                  await context
                                      .read<AbsensiProvider>()
                                      .deleteAbsensi(a.id);
                                  if (!mounted) return;
                                  context
                                      .read<AbsensiProvider>()
                                      .fetchAbsensi();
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
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AbsensiFormPage(),
            ),
          );
          if (!mounted) return;
          context.read<AbsensiProvider>().fetchAbsensi();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
