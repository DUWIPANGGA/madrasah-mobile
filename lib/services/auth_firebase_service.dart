import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // Tambahkan ini
import 'package:google_sign_in/google_sign_in.dart' as gsign;
import 'package:http/http.dart' as http; // Tambahkan ini
import '../config.dart';

class AuthFirebaseService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final gsign.GoogleSignIn _googleSignIn = gsign.GoogleSignIn();

  Future<UserCredential> signInWithGoogle() async {
    final gsign.GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) {
      throw Exception("Login Google dibatalkan");
    }

    final gsign.GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // 1. Proses login ke Firebase
    UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);

    // 2. Jika berhasil login, kirim Token FCM ke MySQL
    if (userCredential.user != null) {
      await _updateTokenOnServer(userCredential.user!.email!);
    }

    return userCredential;
  }

  // Fungsi Helper untuk mengirim token ke PHP
  Future<void> _updateTokenOnServer(String email) async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await http.post(
          Uri.parse("${AppConfig.baseUrl}/update_token.php"),
          body: {
            "user_id": email,
            "fcm_token": token,
          },
        );
        print("FCM Token berhasil diperbarui di MySQL");
      }
    } catch (e) {
      print("Gagal update token ke MySQL: $e");
    }
  }

  Future<void> signOutGoogle() async {
    // 1. Opsional: Hapus token di MySQL saat logout agar tidak menerima notifikasi lagi
    final user = _firebaseAuth.currentUser;
    if (user != null) {
      try {
        await http.post(
          Uri.parse("${AppConfig.baseUrl}/update_token.php"),
          body: {
            "user_id": user.email,
            "fcm_token": "", // Kosongkan token
          },
        );
      } catch (e) {
        print("Gagal menghapus token saat logout: $e");
      }
    }

    // 2. Logout dari Google dan Firebase
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }
}