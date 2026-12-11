// Job 9: State Management menggunakan Provider
// Job 12: Firebase Authentication

import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  String? get errorMessage => _errorMessage;

  // Mengambil status pengguna yang sedang login.
  Future<void> checkAuthStatus() async {
    final firebaseUser = _authService.currentUser;

    if (firebaseUser == null) {
      _user = null;
      notifyListeners();
      return;
    }

    try {
      final savedUser = await _firestoreService.getUser(firebaseUser.uid);

      _user =
          savedUser ??
          UserModel(
            uid: firebaseUser.uid,
            nama: firebaseUser.displayName ?? 'Pengguna KosFinder',
            email: firebaseUser.email ?? '',
          );

      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _user = UserModel(
        uid: firebaseUser.uid,
        nama: firebaseUser.displayName ?? 'Pengguna KosFinder',
        email: firebaseUser.email ?? '',
      );
      notifyListeners();
    }
  }

  // Registrasi pengguna baru.
  Future<bool> register({
    required String nama,
    required String email,
    required String password,
    String? nomorTelepon,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newUser = await _authService.register(
        nama: nama,
        email: email,
        password: password,
        nomorTelepon: nomorTelepon,
      );

      await _firestoreService.saveUser(newUser);

      _user = newUser;
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login pengguna.
  Future<bool> login({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loggedInUser = await _authService.login(
        email: email,
        password: password,
      );

      final savedUser = await _firestoreService.getUser(loggedInUser.uid);

      if (savedUser == null) {
        await _firestoreService.saveUser(loggedInUser);
      }

      _user = savedUser ?? loggedInUser;
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout pengguna.
  Future<bool> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.logout();
      _user = null;
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Membersihkan pesan error.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
