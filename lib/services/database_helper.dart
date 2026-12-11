// Job 3: OOP dan asynchronous programming
// Job 10: SQLite Database
//
// Mengelola penyimpanan data kos dan favorit secara lokal.

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/kos_model.dart';

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Membuat database SQLite.
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'kosfinder.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kos (
            id TEXT PRIMARY KEY,
            nama TEXT NOT NULL,
            alamat TEXT NOT NULL,
            harga REAL NOT NULL,
            jarak REAL NOT NULL,
            deskripsi TEXT NOT NULL,
            fotoUrl TEXT NOT NULL,
            fasilitas TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            pemilikId TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE favorites (
            kosId TEXT PRIMARY KEY
          )
        ''');
      },
    );
  }

  // Menyimpan atau memperbarui data kos lokal.
  Future<void> saveKos(KosModel kos) async {
    final db = await database;

    await db.insert('kos', {
      ...kos.toMap(),
      'fasilitas': kos.fasilitas.join('|'),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Menyimpan beberapa data kos sekaligus.
  Future<void> saveAllKos(List<KosModel> kosList) async {
    final db = await database;

    final batch = db.batch();

    for (final kos in kosList) {
      batch.insert('kos', {
        ...kos.toMap(),
        'fasilitas': kos.fasilitas.join('|'),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  // Mengambil seluruh data kos dari SQLite.
  Future<List<KosModel>> getAllKos() async {
    final db = await database;
    final result = await db.query('kos');

    return result.map((row) {
      return KosModel.fromJson({
        ...row,
        'fasilitas': (row['fasilitas'] as String)
            .split('|')
            .where((item) => item.isNotEmpty)
            .toList(),
      });
    }).toList();
  }

  // Mengambil data kos berdasarkan ID.
  Future<KosModel?> getKosById(String id) async {
    final db = await database;

    final result = await db.query(
      'kos',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    final row = result.first;

    return KosModel.fromJson({
      ...row,
      'fasilitas': (row['fasilitas'] as String)
          .split('|')
          .where((item) => item.isNotEmpty)
          .toList(),
    });
  }

  // Menghapus data kos dari SQLite.
  Future<void> deleteKos(String id) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete('kos', where: 'id = ?', whereArgs: [id]);

      await txn.delete('favorites', where: 'kosId = ?', whereArgs: [id]);
    });
  }

  // Menambahkan kos ke daftar favorit.
  Future<void> addFavorite(String kosId) async {
    final db = await database;

    await db.insert('favorites', {
      'kosId': kosId,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  // Menghapus kos dari daftar favorit.
  Future<void> removeFavorite(String kosId) async {
    final db = await database;

    await db.delete('favorites', where: 'kosId = ?', whereArgs: [kosId]);
  }

  // Memeriksa apakah kos merupakan favorit.
  Future<bool> isFavorite(String kosId) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      where: 'kosId = ?',
      whereArgs: [kosId],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  // Mengambil seluruh ID kos favorit.
  Future<List<String>> getFavoriteIds() async {
    final db = await database;

    final result = await db.query('favorites');

    return result.map((row) => row['kosId'] as String).toList();
  }

  // Mengambil seluruh objek kos yang menjadi favorit.
  Future<List<KosModel>> getFavoriteKos() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT kos.*
      FROM kos
      INNER JOIN favorites
      ON kos.id = favorites.kosId
    ''');

    return result.map((row) {
      return KosModel.fromJson({
        ...row,
        'fasilitas': (row['fasilitas'] as String)
            .split('|')
            .where((item) => item.isNotEmpty)
            .toList(),
      });
    }).toList();
  }
}
