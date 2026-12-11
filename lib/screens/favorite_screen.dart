// Job 4, Job 5, Job 6, Job 8, Job 9, dan Job 10
// Halaman untuk menampilkan daftar kos favorit pengguna.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos_model.dart';
import '../providers/kos_provider.dart';
import '../widgets/kos_card.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<KosProvider>().loadFavorites();
      }
    });
  }

  void _bukaDetail(KosModel kos) {
    Navigator.pushNamed(context, '/detail', arguments: kos);
  }

  @override
  Widget build(BuildContext context) {
    final kosProvider = context.watch<KosProvider>();
    final daftarFavorit = kosProvider.favoriteKosList;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text(
          'Kos Favorit',
          style: TextStyle(
            color: Color(0xFF52664F),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF5F7F2),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF52664F)),
      ),
      body: SafeArea(
        child: kosProvider.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF71866B)),
              )
            : daftarFavorit.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 75,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum Ada Kos Favorit',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF52664F),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Kos yang kamu tandai sebagai favorit '
                        'akan ditampilkan di sini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54, height: 1.5),
                      ),
                    ],
                  ),
                ),
              )
            : RefreshIndicator(
                onRefresh: kosProvider.loadFavorites,
                color: const Color(0xFF71866B),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: daftarFavorit.length,
                  itemBuilder: (context, index) {
                    final kos = daftarFavorit[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: KosCard(
                        kos: kos,
                        isFavorite: true,
                        onTap: () => _bukaDetail(kos),
                        onFavoriteTap: () async {
                          await kosProvider.toggleFavorite(kos.id);
                        },
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
