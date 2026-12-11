// Job 3, Job 4, Job 5, Job 6, Job 7, Job 8, Job 9, dan Job 11
// Halaman detail informasi kos.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos_model.dart';
import '../providers/kos_provider.dart';
import '../utils/helpers.dart';
import '../providers/auth_provider.dart';

class DetailKosScreen extends StatelessWidget {
  const DetailKosScreen({super.key});

  Future<void> _hapusKos(BuildContext context, KosModel kos) async {
    final konfirmasi = await AppHelpers.showConfirmationDialog(
      context,
      title: 'Hapus Kos',
      message: 'Apakah kamu yakin ingin menghapus "${kos.nama}"?',
    );

    if (!konfirmasi || !context.mounted) return;

    await context.read<KosProvider>().deleteKos(kos.id);

    if (!context.mounted) return;

    Navigator.pop(context, true);

    AppHelpers.showSnackBar(context, 'Data kos berhasil dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final kos = ModalRoute.of(context)!.settings.arguments as KosModel;
    final kosProvider = context.watch<KosProvider>();
    final authProvider = context.watch<AuthProvider>();

    final isFavorite = kosProvider.isFavorite(kos.id);
    final isAdmin = authProvider.user?.role == 'admin';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text(
          'Detail Kos',
          style: TextStyle(
            color: Color(0xFF52664F),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF5F7F2),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF52664F)),
        actions: [
          IconButton(
            onPressed: () {
              kosProvider.toggleFavorite(kos.id);
            },
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : const Color(0xFF52664F),
            ),
            tooltip: 'Favorit',
          ),
          if (isAdmin)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  Navigator.pushNamed(context, '/edit-kos', arguments: kos);
                } else if (value == 'delete') {
                  _hapusKos(context, kos);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 10),
                      Text('Edit Kos'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.red),
                      SizedBox(width: 10),
                      Text('Hapus Kos', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto kos.
            SizedBox(
              width: double.infinity,
              height: 250,
              child: kos.fotoUrl.isNotEmpty
                  ? Image.network(
                      kos.fotoUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;

                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF71866B),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: Icon(
                              Icons.home_work_outlined,
                              size: 70,
                              color: Colors.grey,
                            ),
                          ),
                        );
                      },
                    )
                  : Container(
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(
                          Icons.home_work_outlined,
                          size: 70,
                          color: Colors.grey,
                        ),
                      ),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama dan alamat kos.
                  Text(
                    kos.nama,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF52664F),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Color(0xFF71866B),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          kos.alamat,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Informasi harga dan jarak.
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Harga per Bulan',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                AppHelpers.formatRupiah(kos.harga),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF52664F),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 45,
                          width: 1,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Jarak ke Kampus',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${kos.jarak} km',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF52664F),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Deskripsi kos.
                  const Text(
                    'Deskripsi Kos',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  Text(
                    kos.deskripsi.isNotEmpty
                        ? kos.deskripsi
                        : 'Belum ada deskripsi untuk kos ini.',
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Daftar fasilitas.
                  const Text(
                    'Fasilitas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  kos.fasilitas.isEmpty
                      ? const Text(
                          'Belum ada informasi fasilitas.',
                          style: TextStyle(color: Colors.black54),
                        )
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: kos.fasilitas.map((fasilitas) {
                            return Chip(
                              avatar: const Icon(
                                Icons.check_circle_outline,
                                size: 18,
                                color: Color(0xFF71866B),
                              ),
                              label: Text(fasilitas),
                              backgroundColor: Colors.white,
                              side: BorderSide(color: Colors.grey.shade300),
                            );
                          }).toList(),
                        ),
                  const SizedBox(height: 24),

                  // Informasi koordinat.
                  const Text(
                    'Lokasi Koordinat',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Latitude: ${kos.latitude}'),
                        const SizedBox(height: 8),
                        Text('Longitude: ${kos.longitude}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  if (isAdmin) ...[
                    // Tombol edit.
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            '/edit-kos',
                            arguments: kos,
                          );
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit Informasi Kos'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF71866B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Tombol hapus.
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => _hapusKos(context, kos),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Hapus Kos'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
