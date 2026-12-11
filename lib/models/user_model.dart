// Job 2: Dart Basics
// Job 3: OOP, Constructor, Null Safety, dan JSON Mapping
//
// Model untuk menyimpan informasi pengguna KosFinder.

class UserModel {
  final String uid;
  final String nama;
  final String email;
  final String? nomorTelepon;
  final String role;

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    this.nomorTelepon,
    this.role = 'user',
  });

  // Mengubah data JSON menjadi objek UserModel.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      nomorTelepon: json['nomorTelepon']?.toString(),
      role: json['role']?.toString() ?? 'user',
    );
  }

  // Mengubah objek UserModel menjadi Map.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nama': nama,
      'email': email,
      'nomorTelepon': nomorTelepon,
      'role': role,
    };
  }

  // Membuat salinan objek dengan perubahan data tertentu.
  UserModel copyWith({
    String? uid,
    String? nama,
    String? email,
    String? nomorTelepon,
    String? role,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      nomorTelepon: nomorTelepon ?? this.nomorTelepon,
      role: role ?? this.role,
    );
  }
}
