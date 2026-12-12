# KosFinder – Aplikasi Pencarian Kos Sekitar Kampus

KosFinder merupakan aplikasi mobile berbasis Flutter yang dikembangkan untuk membantu mahasiswa mencari informasi tempat kos di sekitar kampus. Aplikasi menyediakan daftar kos, pencarian berdasarkan nama atau alamat, filter harga dan fasilitas, detail informasi kos, serta fitur favorit.

Aplikasi memiliki dua jenis pengguna, yaitu **User** dan **Admin**. User dapat mencari dan melihat informasi kos, sedangkan Admin memiliki hak akses untuk mengelola data kos melalui fitur tambah, ubah, dan hapus.

KosFinder menggunakan Firebase untuk autentikasi dan penyimpanan data, SQLite untuk penyimpanan lokal, SharedPreferences untuk pengaturan aplikasi, serta REST API Nominatim OpenStreetMap untuk memperoleh koordinat berdasarkan alamat kos.

## Identitas Kelompok

Lengkapi identitas kelompok sebelum mengumpulkan proyek.

| Keterangan | Identitas |
|---|---|
| Nama/Nomor Kelompok | [Isi nama atau nomor kelompok] |
| Anggota 1 | Neshia Septiarifa – 24051130001 |
| Anggota 2 | Aulia Nur Fatmi – [NIM] |

## Fitur Aplikasi

### 1. User

- Registrasi akun menggunakan email dan kata sandi.
- Login dan logout menggunakan Firebase Authentication.
- Melihat daftar kos yang tersedia.
- Mencari kos berdasarkan nama atau alamat.
- Memfilter kos berdasarkan harga dan fasilitas.
- Melihat detail informasi kos, seperti nama, alamat, harga, fasilitas, dan koordinat lokasi.
- Menambahkan atau menghapus kos dari daftar favorit.
- Mengatur tampilan aplikasi ke mode terang atau mode gelap.

User hanya dapat melihat informasi kos dan tidak memiliki akses untuk menambah, mengubah, atau menghapus data kos.

### 2. Admin

- Login menggunakan akun dengan hak akses Admin.
- Melihat daftar dan detail kos.
- Menambahkan data kos.
- Mengubah informasi kos.
- Menghapus data kos.
- Mengisi alamat kos dan mencari koordinat lokasi menggunakan layanan Nominatim OpenStreetMap.

Pendaftaran melalui aplikasi secara otomatis memberikan peran `user`. Akun Admin disiapkan melalui Firebase Console dengan mengatur nilai `role` pada dokumen profil pengguna menjadi `admin`.

## Teknologi dan Pustaka

| Teknologi/Pustaka | Kegunaan |
|---|---|
| Flutter dan Dart | Pengembangan aplikasi mobile. |
| Material Design | Membuat tampilan dan komponen antarmuka aplikasi. |
| Provider | Mengelola status aplikasi yang digunakan lintas halaman. |
| ChangeNotifier | Memberikan pemberitahuan ketika status atau data mengalami perubahan. |
| Firebase Authentication | Mengelola registrasi, login, dan logout pengguna. |
| Cloud Firestore | Menyimpan data profil pengguna dan data kos. |
| SQLite (`sqflite`) | Menyimpan data kos secara lokal dan data favorit. |
| SharedPreferences | Menyimpan pengaturan aplikasi, seperti pilihan tema. |
| HTTP | Mengirim permintaan ke layanan REST API. |
| Nominatim OpenStreetMap | Memperoleh koordinat lintang dan bujur berdasarkan alamat. |

## Struktur Data dan Penyimpanan

### 1. Cloud Firestore

KosFinder menggunakan Cloud Firestore untuk menyimpan data pengguna dan data kos melalui dua koleksi utama.

**Koleksi `users`**

Menyimpan informasi profil pengguna yang terhubung dengan akun Firebase Authentication.

Field yang digunakan:

- `uid`: identitas pengguna dari Firebase Authentication.
- `nama`: nama pengguna.
- `email`: alamat email pengguna.
- `nomorTelepon`: nomor telepon pengguna.
- `role`: hak akses pengguna, yaitu `user` atau `admin`.

**Koleksi `kos`**

Menyimpan informasi tempat kos yang dikelola melalui aplikasi.

Field yang digunakan:

- `id`: identitas data kos.
- `nama`: nama tempat kos.
- `alamat`: alamat tempat kos.
- `harga`: harga kos.
- `jarak`: informasi jarak.
- `deskripsi`: keterangan mengenai kos.
- `fotoUrl`: alamat URL gambar kos.
- `fasilitas`: daftar fasilitas yang tersedia.
- `latitude`: koordinat lintang.
- `longitude`: koordinat bujur.
- `pemilikId`: identitas pemilik atau pengelola kos.

### 2. Penyimpanan Lokal SQLite

KosFinder menggunakan SQLite melalui pustaka `sqflite` untuk menyimpan data secara lokal. Database lokal bernama `kosfinder.db` memiliki tabel utama:

- `kos`: menyimpan salinan data kos yang diperoleh dari Cloud Firestore.
- `favorites`: menyimpan ID kos yang ditandai sebagai favorit pada perangkat.

Data kos utama dikelola melalui Cloud Firestore dan disimpan kembali sebagai salinan lokal. Sementara itu, data favorit disimpan secara lokal pada perangkat dan belum disinkronkan dengan akun Cloud Firestore.

### 3. SharedPreferences

SharedPreferences digunakan untuk menyimpan pengaturan aplikasi, khususnya pilihan tema terang atau mode gelap. Dengan demikian, pilihan tema dapat dipertahankan ketika aplikasi dibuka kembali.

### 4. Data Kos Awal

Apabila koleksi `kos` pada Cloud Firestore masih kosong, aplikasi menyediakan lima data kos contoh di wilayah Sleman, Yogyakarta. Data tersebut digunakan sebagai data awal untuk kebutuhan pengujian aplikasi dan bukan merupakan daftar kos resmi.

## Integrasi REST API Nominatim OpenStreetMap

KosFinder menggunakan Nominatim, yaitu layanan geocoding dari OpenStreetMap, untuk memperoleh koordinat lokasi berdasarkan alamat yang dimasukkan oleh Admin.

Geocoding merupakan proses mengubah informasi alamat menjadi koordinat geografis berupa latitude dan longitude. Layanan ini digunakan untuk membantu menentukan lokasi tempat kos.

### Alur Integrasi API

1. Admin memasukkan alamat tempat kos pada formulir data kos.
2. Aplikasi mengirimkan permintaan HTTPS melalui pustaka HTTP ke layanan Nominatim.
3. Nominatim memberikan respons dalam format JSON yang berisi hasil pencarian lokasi.
4. Data JSON diolah oleh aplikasi melalui proses pemetaan data (`fromJson()`).
5. `FutureBuilder` digunakan untuk menampilkan kondisi proses pencarian, mulai dari loading, hasil pencarian, hingga pesan error apabila terjadi kegagalan.
6. Admin dapat memilih hasil koordinat yang diperoleh untuk mengisi latitude dan longitude pada formulir data kos.

### Konfigurasi API

Konfigurasi layanan geocoding ditempatkan pada:

`lib/config/api_config.dart`

Konfigurasi tersebut digunakan untuk mengatur kebutuhan permintaan ke layanan Nominatim, seperti endpoint, identitas permintaan (`User-Agent`), batas waktu permintaan, dan jumlah hasil pencarian.

Nominatim tidak memerlukan API key untuk penggunaan layanan pencarian geocoding ini. Oleh karena itu, aplikasi tidak menggunakan kunci API khusus untuk layanan tersebut.

Permintaan ke layanan Nominatim menggunakan HTTPS dan dilengkapi dengan batas waktu permintaan (timeout) agar proses pencarian tidak berlangsung tanpa batas ketika terjadi kendala jaringan.

### Keterbatasan Geocoding

Aplikasi telah dapat memperoleh koordinat lokasi berdasarkan alamat yang dimasukkan. Namun, hasil pencarian belum selalu menunjukkan titik bangunan kos secara presisi. Pada beberapa alamat lengkap, hasil pencarian dapat mengarah ke wilayah yang lebih umum, seperti desa, kecamatan, atau kabupaten.

Hal tersebut dipengaruhi oleh ketersediaan dan kelengkapan data alamat pada OpenStreetMap.

## Persiapan dan Cara Menjalankan Aplikasi

### Persyaratan

Sebelum menjalankan KosFinder, pastikan perangkat pengembangan telah memiliki:

- Flutter SDK versi stabil.
- Dart SDK yang disertakan dengan Flutter.
- Android Studio atau perangkat pengembangan yang memiliki Android SDK.
- Emulator Android atau perangkat Android.
- Koneksi internet untuk mengakses Firebase dan layanan Nominatim.

### Langkah Menjalankan

1. Unduh atau klon repositori proyek KosFinder.
2. Buka folder proyek menggunakan Visual Studio Code atau editor lainnya.
3. Pastikan konfigurasi Firebase tersedia pada proyek.
4. Buka terminal pada direktori utama proyek.
5. Jalankan perintah berikut:

   ```bash
   flutter pub get
   ```

6. Setelah seluruh dependensi selesai dipasang, jalankan aplikasi menggunakan:

   ```bash
   flutter run
   ```

Aplikasi dapat dijalankan melalui emulator Android atau perangkat Android yang terhubung dengan komputer.

Untuk menggunakan proyek dengan konfigurasi Firebase sendiri, pastikan Firebase Authentication dan Cloud Firestore telah diaktifkan serta konfigurasi Firebase untuk platform Android telah disesuaikan.

## Konfigurasi Firebase

### 1. Firebase Authentication

Firebase Authentication digunakan untuk mengelola akun pengguna.

Sebelum menjalankan fitur autentikasi, aktifkan metode **Email/Password** pada bagian Authentication di Firebase Console.

Fitur autentikasi yang tersedia meliputi:

- Registrasi akun.
- Login akun.
- Logout akun.

### 2. Cloud Firestore

Cloud Firestore digunakan untuk menyimpan profil pengguna dan data kos. Buat database Cloud Firestore pada proyek Firebase yang digunakan dan pastikan konfigurasi aksesnya sesuai dengan kebutuhan aplikasi.

### 3. Membuat Akun User

Akun User dapat dibuat langsung melalui halaman registrasi pada aplikasi. Setelah proses registrasi berhasil, akun akan terdaftar pada Firebase Authentication dan informasi profil pengguna disimpan pada koleksi `users` di Cloud Firestore.

Akun yang didaftarkan melalui halaman registrasi secara otomatis memiliki peran `user`.

### 4. Menyiapkan Akun Admin

Akun Admin disiapkan secara manual melalui Firebase Console.

Langkah-langkahnya:

1. Buat akun menggunakan email dan kata sandi melalui Firebase Authentication.
2. Salin UID akun yang telah dibuat.
3. Buka Cloud Firestore dan pilih koleksi `users`.
4. Buat dokumen dengan ID yang sama dengan UID akun tersebut.
5. Isi data profil dan atur nilai `role` menjadi `admin`.
6. Gunakan akun tersebut untuk login melalui halaman Admin pada aplikasi.

Contoh struktur dokumen profil Admin:

```json
{
  "uid": "UID_AKUN_ADMIN",
  "nama": "Administrator",
  "email": "admin@contoh.com",
  "nomorTelepon": null,
  "role": "admin"
}
```

Jangan mencantumkan kata sandi atau kredensial pribadi akun uji pada repositori publik.

## 5. akun uji
## Akun Uji

Berikut akun yang dapat digunakan untuk menguji aplikasi KosFinder.

| Jenis Akun | Email | Kata Sandi |
|---|---|---|
| User | dokumentasi9876@gmail.com | dokudoku |
| Admin | dokumentasi29876@email.com | dokumen2 |

## Pemetaan Materi Praktik ke Berkas dan Halaman

Bagian ini menunjukkan penerapan materi praktik pada proyek KosFinder. Pemetaan digunakan sebagai panduan untuk menunjukkan letak penerapan materi melalui kode program dan tampilan aplikasi ketika presentasi.

| Materi | Penerapan pada Proyek | Berkas Utama |
|---|---|---|
| Job 1 – Pengenalan Flutter | Proyek Flutter dapat dijalankan melalui emulator atau perangkat Android. Struktur program dipisahkan ke dalam folder sesuai fungsinya dan dilengkapi README. | `lib/main.dart`, `pubspec.yaml`, `README.md` |
| Job 2 – Dasar Dart | Penggunaan null safety, tipe data, List, Map, serta fungsi bantu untuk mendukung pengolahan data dan logika aplikasi. | `lib/models/kos_model.dart`, `lib/models/user_model.dart`, `lib/utils/` |
| Job 3 – OOP dan Asynchronous Dart | Penggunaan class, constructor, pemetaan data JSON, serta proses asynchronous menggunakan Future, async/await, dan penanganan error. | `lib/models/`, `lib/services/` |
| Job 4 – Widget Flutter | Penggunaan MaterialApp, Scaffold, AppBar, StatelessWidget, StatefulWidget, Text, Image, dan tombol untuk membangun tampilan aplikasi. | `lib/main.dart`, `lib/screens/`, `lib/widgets/` |
| Job 5 – Layout Dasar | Penyusunan elemen antarmuka menggunakan Row, Column, Container, Padding, serta Stack atau Expanded pada halaman aplikasi. | `lib/screens/`, `lib/widgets/` |
| Job 6 – Layout Responsif dan Reusable Widget | Penggunaan ListView atau GridView untuk menampilkan daftar kos, custom widget yang dapat digunakan kembali, serta penyesuaian tampilan menggunakan SafeArea atau MediaQuery. | `lib/screens/home_screen.dart`, `lib/widgets/kos_card.dart`, `lib/widgets/facility_chip.dart` |
| Job 7 – Materi Praktik Modul 7 | Penerapan disesuaikan dengan materi dan instruksi pada lab sheet Job 7. | Disesuaikan dengan kode yang menjadi bukti penerapan Job 7. |
| Job 8 – Navigasi Multi-Halaman | Navigasi antarhalaman, named routes, pengiriman dan pengembalian data antarhalaman, serta navigasi utama aplikasi. | `lib/main.dart`, `lib/screens/` |
| Job 9 – State Management | Penggunaan Provider dan ChangeNotifier untuk mengelola status autentikasi, data kos, dan pengaturan aplikasi. | `lib/providers/auth_provider.dart`, `lib/providers/kos_provider.dart`, `lib/providers/settings_provider.dart`, `lib/main.dart` |
| Job 10 – Penyimpanan Data Lokal | Penggunaan SQLite untuk menyimpan data kos dan favorit serta SharedPreferences untuk menyimpan pengaturan aplikasi. | `lib/services/database_helper.dart`, `lib/providers/settings_provider.dart` |
| Job 11 – Materi Praktik Modul 11 | Penerapan disesuaikan dengan materi dan instruksi pada lab sheet Job 11. | Disesuaikan dengan kode yang menjadi bukti penerapan Job 11. |
| Job 12 – Autentikasi dan Firebase | Registrasi, login, dan logout menggunakan Firebase Authentication serta penyimpanan profil pengguna dan data kos pada Cloud Firestore. | `lib/services/auth_service.dart`, `lib/services/firestore_service.dart`, `lib/providers/auth_provider.dart` |
| Integrasi REST API | Penggunaan HTTP untuk mengakses Nominatim, pemetaan respons JSON, FutureBuilder, loading, error, timeout, dan HTTPS. | `lib/config/api_config.dart`, `lib/services/geocoding_service.dart`, `lib/screens/form_kos_screen.dart` |

**Catatan:** Job 7 dan Job 11 perlu dicocokkan kembali dengan lab sheet masing-masing agar penjelasan dan bukti penerapannya benar-benar sesuai dengan materi yang diberikan dosen. Selain itu, pastikan penerapan pengiriman dan pengembalian data pada Job 8 dapat ditunjukkan melalui kode dan alur aplikasi.

## Struktur Folder Proyek

Berikut struktur folder utama KosFinder:

```text
KosFinder/
├── android/
├── ios/
├── lib/
│   ├── config/
│   │   └── api_config.dart
│   ├── models/
│   │   ├── kos_model.dart
│   │   └── user_model.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── kos_provider.dart
│   │   └── settings_provider.dart
│   ├── screens/
│   │   ├── detail_kos_screen.dart
│   │   ├── favorite_screen.dart
│   │   ├── form_kos_screen.dart
│   │   ├── home_screen.dart
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   └── settings_screen.dart
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── database_helper.dart
│   │   ├── firestore_service.dart
│   │   └── geocoding_service.dart
│   ├── utils/
│   ├── widgets/
│   │   ├── facility_chip.dart
│   │   └── kos_card.dart
│   ├── firebase_options.dart
│   └── main.dart
├── linux/
├── macos/
├── screenshots/
├── test/
├── web/
├── windows/
├── .gitignore
├── analysis_options.yaml
├── firebase.json
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

Folder `lib/` berisi kode utama aplikasi yang dibagi berdasarkan fungsi masing-masing:

- `config/`: menyimpan konfigurasi layanan API.
- `models/`: menyimpan class model untuk data kos dan pengguna.
- `providers/`: mengelola status aplikasi menggunakan Provider dan ChangeNotifier.
- `screens/`: menyimpan halaman-halaman aplikasi.
- `services/`: menangani proses autentikasi, database lokal, Firestore, dan integrasi geocoding.
- `utils/`: menyimpan fungsi bantu yang digunakan dalam aplikasi.
- `widgets/`: menyimpan komponen antarmuka yang dapat digunakan kembali.

Folder `screenshots/` berisi tangkapan layar halaman utama aplikasi sebagai dokumentasi hasil implementasi.

## Dokumentasi Tampilan Aplikasi

Folder `screenshots/` disediakan untuk menyimpan tangkapan layar halaman-halaman utama KosFinder sebagai bukti bahwa fitur aplikasi telah diterapkan.

Tangkapan layar yang dapat disertakan meliputi:

1. Halaman login.
2. Halaman registrasi.
3. Halaman utama User yang menampilkan daftar kos.
4. Halaman pencarian dan filter kos.
5. Halaman detail kos.
6. Halaman favorit.
7. Halaman pengaturan.
8. Halaman utama Admin.
9. Halaman formulir tambah atau ubah data kos.
10. Halaman pengelolaan data kos.

Sesuaikan daftar tersebut dengan halaman yang benar-benar tersedia dan tangkapan layar yang telah dimasukkan ke folder `screenshots/`.

## Keterbatasan Aplikasi

Beberapa keterbatasan yang diketahui selama pengembangan dan pengujian KosFinder adalah sebagai berikut:

1. **Ketepatan koordinat lokasi**

   Pencarian koordinat menggunakan Nominatim OpenStreetMap belum selalu menghasilkan titik lokasi bangunan kos secara presisi. Pada beberapa alamat, hasil pencarian hanya menunjukkan wilayah yang lebih umum. Hal ini dipengaruhi oleh kelengkapan data alamat pada OpenStreetMap.

2. **Penampilan gambar kos**

   URL gambar dapat dimasukkan ke dalam data kos, tetapi pada pengujian aplikasi gambar tersebut belum berhasil ditampilkan pada halaman aplikasi. Oleh karena itu, bagian pemuatan dan penampilan gambar masih memerlukan pemeriksaan lebih lanjut.

3. **Penyimpanan data favorit**

   Data favorit disimpan pada SQLite di perangkat dan belum disinkronkan dengan akun Cloud Firestore. Dengan demikian, data favorit belum tersedia secara otomatis pada perangkat lain.

## Sumber dan Dokumentasi

Berikut sumber dokumentasi dan pustaka yang digunakan sebagai referensi dalam pengembangan KosFinder:

- Flutter Documentation: https://docs.flutter.dev/
- Dart Documentation: https://dart.dev/guides
- Firebase for Flutter: https://firebase.google.com/docs/flutter/setup
- Firebase Authentication: https://firebase.google.com/docs/auth/flutter/start
- Cloud Firestore: https://firebase.google.com/docs/firestore
- Provider: https://pub.dev/packages/provider
- sqflite: https://pub.dev/packages/sqflite
- SharedPreferences: https://pub.dev/packages/shared_preferences
- HTTP Package: https://pub.dev/packages/http
- Nominatim Documentation: https://nominatim.org/release-docs/latest/api/Search/
- OpenStreetMap: https://www.openstreetmap.org/copyright

