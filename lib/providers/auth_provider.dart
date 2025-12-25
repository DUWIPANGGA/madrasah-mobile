import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config.dart';
import '../services/auth_firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String? _namaLengkap;
  String? _username;
  String? _role;

  bool get isLoggedIn => _isLoggedIn;
  String? get namaLengkap => _namaLengkap;
  String? get username => _username;
  String? get role => _role;

  Future<void> loadFromSharedPrefs() async {
    final pref = await SharedPreferences.getInstance();
    _isLoggedIn = pref.getBool('loggedIn') ?? false;
    _namaLengkap = pref.getString('namaLengkap');
    _username = pref.getString('username');
    _role = pref.getString('role');

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _isLoggedIn = true;
      _namaLengkap = user.displayName ?? _namaLengkap;
      _username = user.email ?? _username;
    }

    notifyListeners();
  }

  Future<void> setLoggedIn(
    bool value, {
    String? namaLengkap,
    String? username,
    String? role,
  }) async {
    _isLoggedIn = value;

    if (value) {
      _namaLengkap = namaLengkap ?? _namaLengkap;
      _username = username ?? _username;
      _role = role ?? _role ?? 'operator';
    } else {
      _namaLengkap = null;
      _username = null;
      _role = null;
    }

    final pref = await SharedPreferences.getInstance();
    if (value) {
      await pref.setBool('loggedIn', true);
      await pref.setString('namaLengkap', _namaLengkap ?? '');
      await pref.setString('username', _username ?? '');
      await pref.setString('role', _role ?? '');
    } else {
      await pref.clear();
    }

    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    final url = Uri.parse("${AppConfig.baseUrl}/login.php");
    final response = await http.post(url, body: {
      'username': username,
      'password': password,
    });

    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      _isLoggedIn = true;
      _namaLengkap = data['data']['nama_lengkap'];
      _username = data['data']['username'];
      _role = data['data']['role'] ?? 'operator';

      final pref = await SharedPreferences.getInstance();
      await pref.setBool('loggedIn', true);
      await pref.setString('namaLengkap', _namaLengkap ?? '');
      await pref.setString('username', _username ?? '');
      await pref.setString('role', _role ?? '');

      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> loginWithGoogle() async {
    try {
      final cred = await AuthFirebaseService().signInWithGoogle();
      final user = cred.user;
      if (user == null) return false;

      _isLoggedIn = true;
      _namaLengkap = user.displayName ?? "User Google";
      _username = user.email ?? user.uid;
      _role = 'operator';

      await http.post(
        Uri.parse("${AppConfig.baseUrl}/user_upsert.php"),
        body: {
          "firebase_uid": user.uid,
          "nama_lengkap": _namaLengkap ?? '',
          "email": user.email ?? '',
          "role": _role!,
        },
      );

      final pref = await SharedPreferences.getInstance();
      await pref.setBool('loggedIn', true);
      await pref.setString('namaLengkap', _namaLengkap ?? '');
      await pref.setString('username', _username ?? '');
      await pref.setString('role', _role!);

      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    await AuthFirebaseService().signOutGoogle();

    final pref = await SharedPreferences.getInstance();
    await pref.clear();

    _isLoggedIn = false;
    _namaLengkap = null;
    _username = null;
    _role = null;

    notifyListeners();
  }
}
