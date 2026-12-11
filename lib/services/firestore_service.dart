// Job 3: OOP dan asynchronous programming
// Job 12: Integrasi Cloud Firestore
//
// Service untuk mengelola data pengguna dan kos.

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/kos_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _kosCollection =>
      _firestore.collection('kos');

  // Menyimpan atau memperbarui data pengguna.
  Future<void> saveUser(UserModel user) async {
    try {
      await _usersCollection
          .doc(user.uid)
          .set(user.toMap(), SetOptions(merge: true))
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      throw Exception('Gagal menyimpan data pengguna: $e');
    }
  }

  // Mengambil data pengguna berdasarkan UID.
  Future<UserModel?> getUser(String uid) async {
    try {
      final snapshot = await _usersCollection
          .doc(uid)
          .get()
          .timeout(const Duration(seconds: 15));

      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      return UserModel.fromJson(snapshot.data()!);
    } catch (e) {
      throw Exception('Gagal mengambil data pengguna: $e');
    }
  }

  // Menambahkan data kos contoh jika koleksi Firestore masih kosong.
  Future<void> seedInitialKosIfEmpty() async {
    try {
      final snapshot = await _kosCollection
          .limit(1)
          .get()
          .timeout(const Duration(seconds: 15));

      // Jika sudah ada data, tidak perlu menambahkan data contoh.
      if (snapshot.docs.isNotEmpty) {
        return;
      }

      final List<Map<String, dynamic>> initialKos = [
        {
          'id': 'kos_demo_001',
          'nama': 'Kos Cendana',
          'alamat': 'Pogung, Mlati, Sleman, Yogyakarta',
          'harga': 750000.0,
          'jarak': 1.0,
          'deskripsi': 'Kos nyaman untuk mahasiswa dengan suasana tenang dan akses mudah ke kampus.',
          'fotoUrl': '',
          'fasilitas': ['WiFi', 'Parkir Motor', 'Dapur Bersama'],
          'latitude': -7.7585,
          'longitude': 110.3780,
          'pemilikId': 'demo',
        },
        {
          'id': 'kos_demo_002',
          'nama': 'Kos Putri Melati',
          'alamat': 'Karangwuni, Depok, Sleman, Yogyakarta',
          'harga': 850000.0,
          'jarak': 0.8,
          'deskripsi': 'Kos putri dengan lingkungan nyaman dan fasilitas yang mendukung kegiatan mahasiswa.',
          'fotoUrl': '',
          'fasilitas': ['WiFi', 'AC', 'Kamar Mandi Dalam', 'Parkir Motor'],
          'latitude': -7.7650,
          'longitude': 110.3790,
          'pemilikId': 'demo',
        },
        {
          'id': 'kos_demo_003',
          'nama': 'Kost Griya Mahasiswa',
          'alamat': 'Seturan, Caturtunggal, Sleman, Yogyakarta',
          'harga': 900000.0,
          'jarak': 2.5,
          'deskripsi': 'Tempat tinggal mahasiswa dengan akses mudah ke berbagai tempat makan dan kebutuhan harian.',
          'fotoUrl': '',
          'fasilitas': [
            'WiFi',
            'Kamar Mandi Dalam',
            'Parkir Motor',
            'Dapur Bersama',
          ],
          'latitude': -7.7780,
          'longitude': 110.4140,
          'pemilikId': 'demo',
        },
        {
          'id': 'kos_demo_004',
          'nama': 'Kos Asri Residence',
          'alamat': 'Gejayan, Caturtunggal, Sleman, Yogyakarta',
          'harga': 650000.0,
          'jarak': 1.5,
          'deskripsi': 'Kos sederhana dengan suasana asri dan fasilitas untuk kebutuhan sehari-hari.',
          'fotoUrl': '',
          'fasilitas': ['WiFi', 'Parkir Motor', 'Dapur Bersama'],
          'latitude': -7.7700,
          'longitude': 110.3900,
          'pemilikId': 'demo',
        },
        {
          'id': 'kos_demo_005',
          'nama': 'Kost Harmoni',
          'alamat': 'Condongcatur, Depok, Sleman, Yogyakarta',
          'harga': 1000000.0,
          'jarak': 2.0,
          'deskripsi': 'Kos dengan fasilitas lengkap dan lingkungan yang nyaman untuk mahasiswa.',
          'fotoUrl': '',
          'fasilitas': [
            'WiFi',
            'AC',
            'Kamar Mandi Dalam',
            'Parkir Motor',
            'Dapur Bersama',
          ],
          'latitude': -7.7560,
          'longitude': 110.4090,
          'pemilikId': 'demo',
        },
      ];

      final batch = _firestore.batch();

      for (final kos in initialKos) {
        final document = _kosCollection.doc(kos['id'] as String);

        batch.set(document, kos);
      }

      await batch.commit().timeout(const Duration(seconds: 30));
    } catch (e) {
      throw Exception('Gagal menambahkan data kos awal: $e');
    }
  }

  // Menambahkan data kos baru.
  Future<String> addKos(KosModel kos) async {
    try {
      final document = await _kosCollection
          .add(kos.toMap())
          .timeout(const Duration(seconds: 15));

      await document.update({'id': document.id});

      return document.id;
    } catch (e) {
      throw Exception('Gagal menambahkan data kos: $e');
    }
  }

  // Mengambil seluruh data kos secara realtime.
  Stream<List<KosModel>> getKosStream() {
    return _kosCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((document) {
        return KosModel.fromJson({...document.data(), 'id': document.id});
      }).toList();
    });
  }

  // Mengambil seluruh data kos satu kali.
  Future<List<KosModel>> getAllKos() async {
    try {
      final snapshot = await _kosCollection.get().timeout(
        const Duration(seconds: 15),
      );

      return snapshot.docs.map((document) {
        return KosModel.fromJson({...document.data(), 'id': document.id});
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar kos: $e');
    }
  }

  // Mengambil satu data kos berdasarkan ID.
  Future<KosModel?> getKosById(String id) async {
    try {
      final snapshot = await _kosCollection
          .doc(id)
          .get()
          .timeout(const Duration(seconds: 15));

      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      return KosModel.fromJson({...snapshot.data()!, 'id': snapshot.id});
    } catch (e) {
      throw Exception('Gagal mengambil detail kos: $e');
    }
  }

  // Memperbarui informasi kos.
  Future<void> updateKos(KosModel kos) async {
    try {
      await _kosCollection
          .doc(kos.id)
          .update(kos.toMap())
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      throw Exception('Gagal memperbarui data kos: $e');
    }
  }

  // Menghapus data kos.
  Future<void> deleteKos(String id) async {
    try {
      await _kosCollection
          .doc(id)
          .delete()
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      throw Exception('Gagal menghapus data kos: $e');
    }
  }
}
