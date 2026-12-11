// Job 3: OOP dan asynchronous programming
// Job 12: Firebase Authentication
//
// Service untuk mengelola autentikasi pengguna.

import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Mengambil pengguna yang sedang login.
  User? get currentUser => _auth.currentUser;

  // Mengambil status autentikasi secara realtime.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Registrasi akun baru.
  Future<UserModel> register({
    required String nama,
    required String email,
    required String password,
    String? nomorTelepon,
  }) async {
    try {
      final credential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          )
          .timeout(const Duration(seconds: 15));

      final user = credential.user;

      if (user == null) {
        throw Exception('Registrasi gagal. Pengguna tidak ditemukan.');
      }

      await user.updateDisplayName(nama.trim());

      return UserModel(
        uid: user.uid,
        nama: nama.trim(),
        email: user.email ?? email.trim(),
        nomorTelepon: nomorTelepon,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw Exception('Terjadi kesalahan saat registrasi: $e');
    }
  }

  // Login menggunakan email dan password.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth
          .signInWithEmailAndPassword(email: email.trim(), password: password)
          .timeout(const Duration(seconds: 15));

      final user = credential.user;

      if (user == null) {
        throw Exception('Login gagal. Data pengguna tidak ditemukan.');
      }

      return UserModel(
        uid: user.uid,
        nama: user.displayName ?? 'Pengguna KosFinder',
        email: user.email ?? email.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw Exception('Terjadi kesalahan saat login: $e');
    }
  }

  // Logout dari akun Firebase.
  Future<void> logout() async {
    try {
      await _auth.signOut().timeout(const Duration(seconds: 15));
    } catch (e) {
      throw Exception('Gagal logout: $e');
    }
  }

  // Mengubah kode error Firebase menjadi pesan yang mudah dipahami.
  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah digunakan.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
      case 'user-not-found':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'wrong-password':
        return 'Password yang dimasukkan salah.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'network-request-failed':
        return 'Periksa koneksi internet kamu.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      default:
        return 'Autentikasi gagal. Silakan coba kembali.';
    }
  }
}
