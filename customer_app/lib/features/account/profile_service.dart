import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserProfile {
  final String name;
  final String email;
  final String phone;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
  });
}

class ProfileService {
  /// Profil pelanggan yang sedang login, diperbarui real-time.
  Stream<UserProfile?> profile() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value(null);

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .map((doc) {
      final d = doc.data();
      if (d == null) return null;
      return UserProfile(
        name: d['name'] ?? '',
        email: d['email'] ?? user.email ?? '',
        phone: d['phone'] ?? '',
      );
    });
  }
}