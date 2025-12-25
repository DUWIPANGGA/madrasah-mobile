import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'package:emadrasah2_app/providers/auth_provider.dart';
import 'package:emadrasah2_app/pages/guru/guru_list_page.dart';
import 'package:emadrasah2_app/pages/santri/santri_list_page.dart';
import 'package:emadrasah2_app/pages/absensi/absensi_list_page.dart';
import 'package:emadrasah2_app/pages/jadwal/jadwal_list_page.dart';
import 'package:emadrasah2_app/pages/laporan/laporan_list_page.dart';
import 'package:emadrasah2_app/pages/settings/settings_page.dart'; // ✅ buat page settings

import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _bottomIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: const [
            Text(
              "Madrasah Al-Ikhlas",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              "Sindangkerta",
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),

      // ================= BODY =================
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        children: [
          // DATA GURU (image)
          _MenuCard(
            imageAsset: "assets/images/guru.png",
            label: "Data Guru",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GuruListPage()),
              );
            },
          ),

          // DATA SANTRI (operator & admin)
          if (auth.role == 'operator' || auth.role == 'admin')
            _MenuCard(
              imageAsset: "assets/images/santri.png",
              label: "Data Santri",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SantriListPage()),
                );
              },
            ),

          // ✅ ABSEN GURU (guru & admin) — SEKARANG ADA CARD-NYA
          if (auth.role == 'guru' || auth.role == 'admin')
            _MenuCard(
              imageAsset: "assets/images/absen_guru.png", // kalau belum ada, pakai icon fallback di bawah
              iconFallback: FontAwesomeIcons.clipboardCheck,
              label: "Absen Guru",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AbsensiListPage()),
                );
              },
            ),

          // JADWAL PELAJARAN (image)
          _MenuCard(
            imageAsset: "assets/images/jadwal.png",
            label: "Jadwal Pelajaran",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const JadwalListPage()),
              );
            },
          ),

          // LAPORAN (operator & admin)
          if (auth.role == 'operator' || auth.role == 'admin')
            _MenuCard(
              iconFallback: FontAwesomeIcons.calendarDays,
              label: "Laporan Bulanan",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LaporanListPage()),
                );
              },
            ),

          // LOGOUT
          _MenuCard(
            iconFallback: FontAwesomeIcons.rightFromBracket,
            label: "Logout",
            onTap: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (_) => false,
                );
              }
            },
          ),
        ],
      ),

      // ================= BOTTOM NAV: HOME + SETTINGS =================
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomIndex,
        selectedItemColor: Colors.green,
        onTap: (i) {
          setState(() => _bottomIndex = i);

          if (i == 0) {
            // HOME -> stay
          } else if (i == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Settings",
          ),
        ],
      ),
    );
  }
}

// ===================================================================
// MENU CARD (IMAGE dengan fallback ICON) + animasi tap
// ===================================================================
class _MenuCard extends StatefulWidget {
  final String label;
  final String? imageAsset;
  final IconData? iconFallback;
  final VoidCallback onTap;

  const _MenuCard({
    required this.label,
    this.imageAsset,
    this.iconFallback,
    required this.onTap,
  });

  @override
  State<_MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends State<_MenuCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.95,
      upperBound: 1,
      value: 1,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _down(_) => _controller.reverse();
  void _up(_) {
    _controller.forward();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = widget.imageAsset != null && widget.imageAsset!.isNotEmpty;

    return GestureDetector(
      onTapDown: _down,
      onTapUp: _up,
      onTapCancel: () => _controller.forward(),
      child: ScaleTransition(
        scale: _controller,
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (hasImage)
                Image.asset(
                  widget.imageAsset!,
                  height: 44,
                  errorBuilder: (_, __, ___) => Icon(
                    widget.iconFallback ?? Icons.image_not_supported,
                    size: 34,
                    color: Colors.green,
                  ),
                )
              else
                Icon(
                  widget.iconFallback ?? Icons.apps,
                  size: 34,
                  color: Colors.green,
                ),
              const SizedBox(height: 10),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
