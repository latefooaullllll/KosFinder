// Job 2: Dart Basics
// Job 3: OOP, Constructor, Null Safety, dan JSON Mapping
// Job 12: Integrasi data Cloud Firestore dan SQLite
//
// Model untuk menyimpan informasi kos.

class KosModel {
  final String id;
  final String nama;
  final String alamat;
  final double harga;
  final double jarak;
  final String deskripsi;
  final String fotoUrl;
  final List<String> fasilitas;
  final double latitude;
  final double longitude;
  final String pemilikId;

  KosModel({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.harga,
    required this.jarak,
    required this.deskripsi,
    required this.fotoUrl,
    required this.fasilitas,
    required this.latitude,
    required this.longitude,
    required this.pemilikId,
  });

  // Mengubah data Map menjadi objek KosModel.
  factory KosModel.fromJson(Map<String, dynamic> json) {
    return KosModel(
      id: json['id']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      alamat: json['alamat']?.toString() ?? '',
      harga: _toDouble(json['harga']),
      jarak: _toDouble(json['jarak']),
      deskripsi: json['deskripsi']?.toString() ?? '',
      fotoUrl: json['fotoUrl']?.toString() ?? '',
      fasilitas: json['fasilitas'] is List
          ? List<String>.from(json['fasilitas'])
          : <String>[],
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      pemilikId: json['pemilikId']?.toString() ?? '',
    );
  }

  // Mengubah objek KosModel menjadi Map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'alamat': alamat,
      'harga': harga,
      'jarak': jarak,
      'deskripsi': deskripsi,
      'fotoUrl': fotoUrl,
      'fasilitas': fasilitas,
      'latitude': latitude,
      'longitude': longitude,
      'pemilikId': pemilikId,
    };
  }

  // Membuat salinan objek dengan perubahan data tertentu.
  KosModel copyWith({
    String? id,
    String? nama,
    String? alamat,
    double? harga,
    double? jarak,
    String? deskripsi,
    String? fotoUrl,
    List<String>? fasilitas,
    double? latitude,
    double? longitude,
    String? pemilikId,
  }) {
    return KosModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      alamat: alamat ?? this.alamat,
      harga: harga ?? this.harga,
      jarak: jarak ?? this.jarak,
      deskripsi: deskripsi ?? this.deskripsi,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      fasilitas: fasilitas ?? this.fasilitas,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      pemilikId: pemilikId ?? this.pemilikId,
    );
  }

  // Mengubah berbagai tipe angka menjadi double.
  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}
