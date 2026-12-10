import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Stream<User?> get authChanges => _auth.authStateChanges();

  /// Di web, "Ingat saya" menentukan apakah sesi login bertahan setelah
  /// tab ditutup (LOCAL) atau hilang saat tab ditutup (SESSION).
  /// Di Android/iOS sesi selalu disimpan, jadi tidak ada yang perlu diatur.
  Future<void> _applyPersistence(bool rememberMe) async {
    if (!kIsWeb) return;
    await _auth.setPersistence(
      rememberMe ? Persistence.LOCAL : Persistence.SESSION,
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    bool rememberMe = true,
  }) async {
    await _applyPersistence(rememberMe);

    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    // Simpan profil. Role SELALU 'customer' untuk pendaftar baru.
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'phone': phone,
      'role': 'customer',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> login(
    String email,
    String password, {
    bool rememberMe = true,
  }) async {
    await _applyPersistence(rememberMe);
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> logout() => _auth.signOut();
}