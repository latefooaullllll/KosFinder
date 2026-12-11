// Job 3 dan Job 12:
// Konfigurasi REST API untuk layanan geocoding OpenStreetMap.

class ApiConfig {
  // URL layanan Nominatim OpenStreetMap.
  static const String geocodingBaseUrl =
      'https://nominatim.openstreetmap.org/search';

  // User-Agent sebagai identitas aplikasi saat mengakses Nominatim.
  static const String userAgent = 'KosFinder/1.0 (Flutter Application)';

  // Batas waktu permintaan API.
  static const Duration requestTimeout = Duration(seconds: 10);

  // Jumlah maksimal hasil pencarian lokasi.
  static const int resultLimit = 1;
}
