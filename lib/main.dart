import 'package:emadrasah2_app/config.dart';
import 'package:emadrasah2_app/pages/home_page.dart';
// Import pages & providers kamu
import 'package:emadrasah2_app/pages/login_page.dart';
import 'package:emadrasah2_app/providers/absensi_provider.dart';
import 'package:emadrasah2_app/providers/auth_provider.dart' as authp;
import 'package:emadrasah2_app/providers/guru_provider.dart';
import 'package:emadrasah2_app/providers/jadwal_provider.dart';
import 'package:emadrasah2_app/providers/laporan_provider.dart';
import 'package:emadrasah2_app/providers/santri_provider.dart';
import 'package:emadrasah2_app/providers/theme_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'firebase_options.dart';

// 1. Fungsi Background Handler (Wajib di luar class)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  debugPrint("Handling a background message: ${message.messageId}");
}


// Fungsi setup token yang sudah kamu buat (tetap ada)
Future<void> setupNotification(String userId) async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  
  // Minta izin notifikasi (Khusus iOS & Android 13+)
  await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  String? token = await messaging.getToken();

  if (token != null) {
    debugPrint("FCM Token: $token");
    try {
      await http.post(
        Uri.parse("${AppConfig.baseUrl}/update_token.php"),
        body: {
          "user_id": userId,
          "fcm_token": token,
        },
      );
    } catch (e) {
      debugPrint("Gagal kirim token ke MySQL: $e");
    }
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Gunakan try-catch dan pastikan inisialisasi hanya sekali
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    // Jika error "duplicate", kita abaikan saja karena artinya sudah ada yang jalan
    debugPrint("Firebase info: $e");
  }

  // Registrasi background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel', // ID ini HARUS SAMA dengan yang di PHP
  'High Importance Notifications',
  description: 'Digunakan untuk notifikasi guru baru.',
  importance: Importance.max,
);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

// Di dalam main() sebelum runApp
await flutterLocalNotificationsPlugin
    .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
    ?.createNotificationChannel(channel);
  runApp(const MadrasahApp());
}

class MadrasahApp extends StatelessWidget {
  const MadrasahApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ... MultiProvider kamu (tetap sama) ...
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => authp.AuthProvider()),
        ChangeNotifierProvider(create: (_) => GuruProvider()),
        ChangeNotifierProvider(create: (_) => SantriProvider()),
        ChangeNotifierProvider(create: (_) => AbsensiProvider()),
        ChangeNotifierProvider(create: (_) => JadwalProvider()),
        ChangeNotifierProvider(create: (_) => LaporanProvider()),
      ],
      child: Builder(
        builder: (context) {
          final theme = context.watch<ThemeProvider>();
          return MaterialApp(
            title: 'Madrasah App',
            debugShowCheckedModeBanner: false,
            themeMode: theme.mode,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
              scaffoldBackgroundColor: const Color(0xFFE8F5E9),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.green,
                brightness: Brightness.dark,
              ),
              scaffoldBackgroundColor: const Color(0xFF121212),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              useMaterial3: true,
            ),
            home: const RootPage(),
          );
        },
      ),
    );
  }
}

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initAuth();
    _initNotificationListeners(); // 3. Panggil listener notifikasi
  }

  // 4. Listener untuk menangani notifikasi saat aplikasi terbuka
  void _initNotificationListeners() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.notification != null) {
        // Tampilkan pesan jika aplikasi sedang dibuka (Foreground)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${message.notification!.title}: ${message.notification!.body}"),
            backgroundColor: Colors.green,
          ),
        );
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("Notifikasi diklik saat aplikasi di background!");
      // Kamu bisa arahkan Navigator ke halaman tertentu di sini
    });
  }

  Future<void> _initAuth() async {
    final authProvider = context.read<authp.AuthProvider>();
    await authProvider.loadFromSharedPrefs();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await authProvider.setLoggedIn(
        true,
        namaLengkap: user.displayName,
        username: user.email,
      );

      // 5. KRUSIAL: Jalankan setupNotification saat user terdeteksi login
      await setupNotification(user.email ?? user.uid);
    }

    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<authp.AuthProvider>();
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return authProvider.isLoggedIn ? const HomePage() : const LoginPage();
  }
}