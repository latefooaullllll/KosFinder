// Job 3: Asynchronous Programming
// Job 12: Integrasi REST API
//
// Service untuk mengubah alamat menjadi koordinat lokasi
// menggunakan Nominatim OpenStreetMap.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class GeocodingService {
  // Mencari koordinat berdasarkan alamat.
  Future<Map<String, double>> getCoordinates(String address) async {
    if (address.trim().isEmpty) {
      throw Exception('Alamat tidak boleh kosong.');
    }

    final uri = Uri.parse(ApiConfig.geocodingBaseUrl).replace(
      queryParameters: {
        'q': address.trim(),
        'format': 'jsonv2',
        'limit': ApiConfig.resultLimit.toString(),
      },
    );

    try {
      final response = await http
          .get(
            uri,
            headers: {
              'User-Agent': ApiConfig.userAgent,
              'Accept': 'application/json',
            },
          )
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil lokasi. Kode: ${response.statusCode}');
      }

      final List<dynamic> data = jsonDecode(response.body);

      if (data.isEmpty) {
        throw Exception('Lokasi tidak ditemukan.');
      }

      final result = data.first;

      return {
        'latitude': double.parse(result['lat'].toString()),
        'longitude': double.parse(result['lon'].toString()),
      };
    } on http.ClientException {
      throw Exception('Tidak dapat terhubung ke layanan geocoding.');
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }

      throw Exception('Terjadi kesalahan saat mencari lokasi: $e');
    }
  }
}
