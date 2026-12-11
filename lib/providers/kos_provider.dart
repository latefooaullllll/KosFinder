// Job 9: State Management menggunakan Provider
// Job 10: SQLite Database
// Job 12: Cloud Firestore dan REST API

import 'package:flutter/material.dart';

import '../models/kos_model.dart';
import '../services/database_helper.dart';
import '../services/firestore_service.dart';
import '../services/geocoding_service.dart';

class KosProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;
  final GeocodingService _geocodingService = GeocodingService();

  List<KosModel> _kosList = [];
  List<KosModel> _filteredKosList = [];
  List<KosModel> _favoriteKosList = [];

  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  double? _maxPrice;
  List<String> _selectedFacilities = [];

  List<KosModel> get kosList => _kosList;
  List<KosModel> get filteredKosList => _filteredKosList;
  List<KosModel> get favoriteKosList => _favoriteKosList;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;
  double? get maxPrice => _maxPrice;
  List<String> get selectedFacilities => _selectedFacilities;

  // Mengambil data lokal, memastikan data awal tersedia,
  // kemudian mengambil data terbaru dari Firestore.
  Future<void> loadKos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final localData = await _databaseHelper.getAllKos();

      if (localData.isNotEmpty) {
        _kosList = localData;
        _applyFilters();
        notifyListeners();
      }

      // Menambahkan data contoh hanya jika Firestore masih kosong.
      await _firestoreService.seedInitialKosIfEmpty();

      // Mengambil data kos dari Firestore.
      final remoteData = await _firestoreService.getAllKos();

      _kosList = remoteData;
      await _databaseHelper.saveAllKos(remoteData);

      _applyFilters();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');

      if (_kosList.isEmpty) {
        try {
          _kosList = await _databaseHelper.getAllKos();
          _applyFilters();
        } catch (_) {
          _kosList = [];
          _filteredKosList = [];
        }
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menambahkan data kos ke Firestore dan SQLite.
  Future<bool> addKos(KosModel kos) async {
    _errorMessage = null;

    try {
      final id = await _firestoreService.addKos(kos);

      final savedKos = kos.copyWith(id: id);

      await _databaseHelper.saveKos(savedKos);

      _kosList.add(savedKos);
      _applyFilters();

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    }
  }

  // Memperbarui data kos.
  Future<bool> updateKos(KosModel kos) async {
    _errorMessage = null;

    try {
      await _firestoreService.updateKos(kos);
      await _databaseHelper.saveKos(kos);

      final index = _kosList.indexWhere((item) => item.id == kos.id);

      if (index != -1) {
        _kosList[index] = kos;
      }

      _applyFilters();
      await loadFavorites();

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    }
  }

  // Menghapus data kos.
  Future<bool> deleteKos(String id) async {
    _errorMessage = null;

    try {
      await _firestoreService.deleteKos(id);
      await _databaseHelper.deleteKos(id);

      _kosList.removeWhere((item) => item.id == id);
      _favoriteKosList.removeWhere((item) => item.id == id);

      _applyFilters();

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    }
  }

  // Mengambil detail kos berdasarkan ID.
  Future<KosModel?> getKosById(String id) async {
    try {
      final remoteKos = await _firestoreService.getKosById(id);

      if (remoteKos != null) {
        await _databaseHelper.saveKos(remoteKos);
        return remoteKos;
      }

      return await _databaseHelper.getKosById(id);
    } catch (_) {
      return await _databaseHelper.getKosById(id);
    }
  }

  // Mencari kos berdasarkan nama atau alamat.
  void searchKos(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  // Mengatur batas maksimal harga.
  void setMaxPrice(double? price) {
    _maxPrice = price;
    _applyFilters();
    notifyListeners();
  }

  // Mengatur fasilitas yang dipilih.
  void setSelectedFacilities(List<String> facilities) {
    _selectedFacilities = List<String>.from(facilities);
    _applyFilters();
    notifyListeners();
  }

  // Menghapus seluruh filter.
  void clearFilters() {
    _searchQuery = '';
    _maxPrice = null;
    _selectedFacilities = [];

    _applyFilters();
    notifyListeners();
  }

  // Menerapkan pencarian dan filter.
  void _applyFilters() {
    _filteredKosList = _kosList.where((kos) {
      final matchesSearch =
          kos.nama.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          kos.alamat.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesPrice = _maxPrice == null || kos.harga <= _maxPrice!;

      final matchesFacilities = _selectedFacilities.every(
        (facility) => kos.fasilitas.contains(facility),
      );

      return matchesSearch && matchesPrice && matchesFacilities;
    }).toList();
  }

  // Mengambil daftar favorit dari SQLite.
  Future<void> loadFavorites() async {
    _favoriteKosList = await _databaseHelper.getFavoriteKos();
    notifyListeners();
  }

  // Memeriksa status favorit.
  bool isFavorite(String kosId) {
    return _favoriteKosList.any((kos) => kos.id == kosId);
  }

  // Menambah atau menghapus favorit.
  Future<void> toggleFavorite(String kosId) async {
    if (isFavorite(kosId)) {
      await _databaseHelper.removeFavorite(kosId);
    } else {
      await _databaseHelper.addFavorite(kosId);
    }

    await loadFavorites();
  }

  // Mengubah alamat menjadi koordinat.
  Future<Map<String, double>> getCoordinates(String address) async {
    return _geocodingService.getCoordinates(address);
  }
}
