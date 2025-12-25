import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:emadrasah2_app/providers/santri_provider.dart';
import 'santri_form_page.dart';

class SantriListPage extends StatefulWidget {
  const SantriListPage({super.key});

  @override
  State<SantriListPage> createState() => _SantriListPageState();
}

class _SantriListPageState extends State<SantriListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<SantriProvider>().fetchSantri());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SantriProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Santri"),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.listSantri.isEmpty
              ? const Center(child: Text("Belum ada data santri"))
              : ListView.builder(
                  itemCount: provider.listSantri.length,
                  itemBuilder: (context, index) {
                    final s = provider.listSantri[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(s.nama),
                        subtitle: Text(
                          "NIS: ${s.nis} • Kelas: ${s.kelas}\nAlamat: ${s.alamat}",
                        ),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SantriFormPage(santri: s),
                                ),
                              );
                            } else if (value == 'hapus') {
                              final ok = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text("Hapus Santri"),
                                      content: Text("Yakin ingin menghapus ${s.nama}?"),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context, false),
                                          child: const Text("Batal"),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(context, true),
                                          child: const Text("Hapus"),
                                        ),
                                      ],
                                    ),
                                  ) ??
                                  false;

                              if (ok) {
                                await provider.deleteSantri(s.id);
                                // optional: refresh kalau provider kamu belum auto update
                                // await provider.fetchSantri();
                              }
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text("Ubah")),
                            PopupMenuItem(value: 'hapus', child: Text("Hapus")),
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
            MaterialPageRoute(builder: (_) => const SantriFormPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
