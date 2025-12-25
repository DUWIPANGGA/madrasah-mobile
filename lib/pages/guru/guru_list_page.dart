import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:emadrasah2_app/config.dart';
import 'package:emadrasah2_app/models/guru.dart';
import 'package:emadrasah2_app/providers/guru_provider.dart';
import 'guru_form_page.dart';
import 'guru_detail_page.dart';

class GuruListPage extends StatefulWidget {
  const GuruListPage({super.key});

  @override
  State<GuruListPage> createState() => _GuruListPageState();
}

class _GuruListPageState extends State<GuruListPage> {
  bool _didFetch = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didFetch) {
      _didFetch = true;
      context.read<GuruProvider>().fetchGuru();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GuruProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Data Guru")),
      body: RefreshIndicator(
        onRefresh: () => context.read<GuruProvider>().fetchGuru(),
        child: provider.loading
            ? const Center(child: CircularProgressIndicator())
            : provider.listGuru.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 200),
                      Center(child: Text("Belum ada data guru")),
                    ],
                  )
                : ListView.builder(
                    itemCount: provider.listGuru.length,
                    itemBuilder: (context, index) {
                      final Guru g = provider.listGuru[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: _GuruAvatar(guru: g),
                          title: Text(g.nama),
                          subtitle: Text("${g.mapel} • ${g.noHp}"),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => GuruDetailPage(guru: g),
                              ),
                            );
                          },
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'edit') {
                                final changed = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => GuruFormPage(guru: g),
                                  ),
                                );
                                if (!mounted) return;
                                if (changed == true) {
                                  context.read<GuruProvider>().fetchGuru();
                                }
                              }

                              if (value == 'hapus') {
                                final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text("Hapus Guru"),
                                        content: Text(
                                          "Yakin ingin menghapus ${g.nama}?",
                                        ),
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
                                  await context
                                      .read<GuruProvider>()
                                      .deleteGuru(g.id);
                                  if (!mounted) return;
                                  context.read<GuruProvider>().fetchGuru();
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
          final changed = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const GuruFormPage(),
            ),
          );
          if (!mounted) return;
          if (changed == true) {
            context.read<GuruProvider>().fetchGuru();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// ================= AVATAR FOTO GURU =================
class _GuruAvatar extends StatelessWidget {
  final Guru guru;
  const _GuruAvatar({required this.guru});

  @override
  Widget build(BuildContext context) {
    final String nama = guru.nama;
    final String? foto = guru.foto?.trim();

    // ❌ tidak ada foto → inisial
    if (foto == null || foto.isEmpty) {
      return CircleAvatar(
        child: Text(
          nama.isNotEmpty ? nama[0].toUpperCase() : "?",
        ),
      );
    }

    // ✅ susun URL foto
    final String url = foto.startsWith('http')
        ? foto
        : "${AppConfig.baseUrl}/$foto";

    return CircleAvatar(
      backgroundColor: Colors.grey.shade200,
      backgroundImage: NetworkImage(url),
      onBackgroundImageError: (_, __) {},
    );
  }
}
