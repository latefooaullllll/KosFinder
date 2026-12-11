// Job 2, Job 3, Job 4, Job 5, Job 6, Job 7, Job 8, Job 9, Job 11, dan Job 12
// Form untuk menambahkan dan mengedit data kos.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos_model.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../utils/helpers.dart';

class FormKosScreen extends StatefulWidget {
  const FormKosScreen({super.key});

  @override
  State<FormKosScreen> createState() => _FormKosScreenState();
}

class _FormKosScreenState extends State<FormKosScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaController = TextEditingController();
  final _alamatController = TextEditingController();
  final _hargaController = TextEditingController();
  final _jarakController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _fotoUrlController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  static const List<String> _daftarFasilitas = [
    'WiFi',
    'AC',
    'Kamar Mandi Dalam',
    'Parkir Motor',
    'Dapur Bersama',
  ];

  final List<String> _fasilitasTerpilih = [];

  KosModel? _kosEdit;
  bool _sudahInisialisasi = false;
  bool _isSaving = false;
  bool _isGeocoding = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_sudahInisialisasi) return;

    final arguments = ModalRoute.of(context)?.settings.arguments;

    if (arguments is KosModel) {
      _kosEdit = arguments;

      _namaController.text = _kosEdit!.nama;
      _alamatController.text = _kosEdit!.alamat;
      _hargaController.text = _kosEdit!.harga.toString();
      _jarakController.text = _kosEdit!.jarak.toString();
      _deskripsiController.text = _kosEdit!.deskripsi;
      _fotoUrlController.text = _kosEdit!.fotoUrl;
      _latitudeController.text = _kosEdit!.latitude.toString();
      _longitudeController.text = _kosEdit!.longitude.toString();

      _fasilitasTerpilih.addAll(_kosEdit!.fasilitas);
    }

    _sudahInisialisasi = true;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _alamatController.dispose();
    _hargaController.dispose();
    _jarakController.dispose();
    _deskripsiController.dispose();
    _fotoUrlController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();

    super.dispose();
  }

  Future<void> _cariKoordinat() async {
    if (_alamatController.text.trim().isEmpty) {
      AppHelpers.showSnackBar(context, 'Masukkan alamat kos terlebih dahulu.');
      return;
    }

    setState(() {
      _isGeocoding = true;
    });

    try {
      final coordinates = await context.read<KosProvider>().getCoordinates(
        _alamatController.text.trim(),
      );

      if (!mounted) return;

      _latitudeController.text = coordinates['latitude'].toString();

      _longitudeController.text = coordinates['longitude'].toString();

      AppHelpers.showSnackBar(context, 'Koordinat lokasi berhasil ditemukan.');
    } catch (e) {
      if (!mounted) return;

      AppHelpers.showSnackBar(context, 'Gagal mencari koordinat: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isGeocoding = false;
        });
      }
    }
  }

  Future<void> _simpanKos() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final kosProvider = context.read<KosProvider>();

    final pengguna = authProvider.user;

    if (pengguna == null) {
      AppHelpers.showSnackBar(context, 'Silakan login terlebih dahulu.');
      return;
    }

    final harga = double.tryParse(_hargaController.text.trim());
    final jarak = double.tryParse(_jarakController.text.trim());
    final latitude = double.tryParse(_latitudeController.text.trim());
    final longitude = double.tryParse(_longitudeController.text.trim());

    if (harga == null ||
        jarak == null ||
        latitude == null ||
        longitude == null) {
      AppHelpers.showSnackBar(
        context,
        'Periksa kembali data angka yang dimasukkan.',
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final kos = KosModel(
      id: _kosEdit?.id ?? '',
      nama: _namaController.text.trim(),
      alamat: _alamatController.text.trim(),
      harga: harga,
      jarak: jarak,
      deskripsi: _deskripsiController.text.trim(),
      fotoUrl: _fotoUrlController.text.trim(),
      fasilitas: List<String>.from(_fasilitasTerpilih),
      latitude: latitude,
      longitude: longitude,
      pemilikId: _kosEdit?.pemilikId ?? pengguna.uid,
    );

    final bool berhasil;

    if (_kosEdit == null) {
      berhasil = await kosProvider.addKos(kos);
    } else {
      berhasil = await kosProvider.updateKos(kos);
    }

    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    if (berhasil) {
      AppHelpers.showSnackBar(
        context,
        _kosEdit == null
            ? 'Data kos berhasil ditambahkan.'
            : 'Data kos berhasil diperbarui.',
      );

      Navigator.pop(context, true);
    } else {
      AppHelpers.showSnackBar(
        context,
        kosProvider.errorMessage ?? 'Gagal menyimpan data kos.',
      );
    }
  }

  String? _validasiWajib(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi.';
    }

    return null;
  }

  String? _validasiAngka(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi.';
    }

    final angka = double.tryParse(value.trim());

    if (angka == null || angka < 0) {
      return 'Masukkan angka yang valid.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _kosEdit != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Informasi Kos' : 'Tambah Kos',
          style: const TextStyle(
            color: Color(0xFF52664F),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF5F7F2),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF52664F)),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Informasi Dasar Kos',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF52664F),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _namaController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Kos',
                  hintText: 'Contoh: Kos Melati',
                  prefixIcon: Icon(Icons.home_outlined),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: _validasiWajib,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _alamatController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Alamat Kos',
                  hintText: 'Masukkan alamat lengkap kos',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: _validasiWajib,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _hargaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Harga per Bulan (Rupiah)',
                  hintText: 'Contoh: 750000',
                  prefixIcon: Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: _validasiAngka,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _jarakController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Jarak ke Kampus (km)',
                  hintText: 'Contoh: 1.5',
                  prefixIcon: Icon(Icons.directions_walk_outlined),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: _validasiAngka,
              ),
              const SizedBox(height: 24),

              const Text(
                'Deskripsi dan Foto',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF52664F),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _deskripsiController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Kos',
                  hintText: 'Jelaskan kondisi dan informasi kos...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: _validasiWajib,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _fotoUrlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'URL Foto Kos',
                  hintText: 'https://contoh.com/foto.jpg',
                  prefixIcon: Icon(Icons.image_outlined),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: _validasiWajib,
              ),
              const SizedBox(height: 24),

              const Text(
                'Fasilitas Kos',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF52664F),
                ),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _daftarFasilitas.map((fasilitas) {
                  final isSelected = _fasilitasTerpilih.contains(fasilitas);

                  return FilterChip(
                    label: Text(fasilitas),
                    selected: isSelected,
                    selectedColor: const Color(0xFFDCE7D8),
                    checkmarkColor: const Color(0xFF52664F),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _fasilitasTerpilih.add(fasilitas);
                        } else {
                          _fasilitasTerpilih.remove(fasilitas);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              const Text(
                'Koordinat Lokasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF52664F),
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                'Gunakan alamat kos untuk mencari koordinat secara otomatis.',
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _isGeocoding ? null : _cariKoordinat,
                  icon: _isGeocoding
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.location_searching),
                  label: Text(
                    _isGeocoding
                        ? 'Mencari Koordinat...'
                        : 'Cari Koordinat dari Alamat',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF52664F),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _latitudeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Latitude',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: _validasiAngka,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _longitudeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Longitude',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: _validasiAngka,
              ),
              const SizedBox(height: 30),

              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _simpanKos,
                  icon: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _isSaving
                        ? 'Menyimpan...'
                        : isEdit
                        ? 'Simpan Perubahan'
                        : 'Simpan Data Kos',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF71866B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
