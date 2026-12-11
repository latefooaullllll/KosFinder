// Job 4, Job 5, Job 6, Job 7, Job 8, Job 9, dan Job 11
// Halaman utama KosFinder untuk menampilkan dan mencari kos.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos_model.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../utils/helpers.dart';
import '../widgets/kos_card.dart';
import '../widgets/facility_chip.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _daftarFasilitas = [
    'WiFi',
    'AC',
    'Kamar Mandi Dalam',
    'Parkir Motor',
    'Dapur Bersama',
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<KosProvider>().loadKos();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _tampilkanFilter() async {
    double? hargaMaksimal;
    final List<String> fasilitasTerpilih = [];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Filter Kos',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Harga Maksimal per Bulan',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),

                    DropdownButtonFormField<double?>(
                      initialValue: hargaMaksimal,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: 'Pilih harga maksimal',
                      ),
                      items: [
                        const DropdownMenuItem<double?>(
                          value: null,
                          child: Text('Semua harga'),
                        ),
                        ...[
                          500000.0,
                          1000000.0,
                          1500000.0,
                          2000000.0,
                          3000000.0,
                        ].map(
                          (harga) => DropdownMenuItem<double?>(
                            value: harga,
                            child: Text(AppHelpers.formatRupiah(harga)),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setModalState(() {
                          hargaMaksimal = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    const Text(
                      'Fasilitas',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _daftarFasilitas.map((fasilitas) {
                        final isSelected = fasilitasTerpilih.contains(
                          fasilitas,
                        );

                        return FacilityChip(
                          facility: fasilitas,
                          isSelected: isSelected,
                          onSelected: (selected) {
                            setModalState(() {
                              if (selected) {
                                fasilitasTerpilih.add(fasilitas);
                              } else {
                                fasilitasTerpilih.remove(fasilitas);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              context.read<KosProvider>().clearFilters();
                              Navigator.pop(bottomSheetContext);
                            },
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              final provider = context.read<KosProvider>();

                              provider.setMaxPrice(hargaMaksimal);
                              provider.setSelectedFacilities(
                                List<String>.from(fasilitasTerpilih),
                              );

                              Navigator.pop(bottomSheetContext);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF71866B),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Terapkan'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _logout() async {
    final konfirmasi = await AppHelpers.showConfirmationDialog(
      context,
      title: 'Keluar Akun',
      message: 'Apakah kamu yakin ingin keluar dari akun?',
    );

    if (!konfirmasi || !mounted) return;

    await context.read<AuthProvider>().logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  void _bukaDetail(KosModel kos) {
    Navigator.pushNamed(context, '/detail', arguments: kos);
  }

  @override
  Widget build(BuildContext context) {
    final kosProvider = context.watch<KosProvider>();
    final authProvider = context.watch<AuthProvider>();

    final daftarKos = kosProvider.filteredKosList;
    final isAdmin = authProvider.user?.role == 'admin';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),
      appBar: AppBar(
        title: const Text(
          'KosFinder',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF52664F),
          ),
        ),
        backgroundColor: const Color(0xFFF5F7F2),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF52664F)),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/favorites');
            },
            icon: const Icon(Icons.favorite_border),
            tooltip: 'Favorit',
          ),
        ],
      ),

      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Color(0xFF71866B)),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 35, color: Color(0xFF71866B)),
                ),
                accountName: Text(
                  authProvider.user?.nama ?? 'Pengguna KosFinder',
                ),
                accountEmail: Text(authProvider.user?.email ?? ''),
              ),

              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text('Beranda'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),

              ListTile(
                leading: const Icon(Icons.favorite_border),
                title: const Text('Kos Favorit'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/favorites');
                },
              ),

              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Pengaturan'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/settings');
                },
              ),

              const Spacer(),

              const Divider(),

              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Keluar',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: _logout,
              ),
            ],
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Temukan Kos Impianmu',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF52664F),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Cari tempat tinggal nyaman di sekitar kampus.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            kosProvider.searchKos(value);
                          },
                          decoration: InputDecoration(
                            hintText: 'Cari nama atau alamat kos...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      kosProvider.searchKos('');
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: _tampilkanFilter,
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFF71866B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(14),
                        ),
                        icon: const Icon(Icons.tune),
                        tooltip: 'Filter kos',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: kosProvider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF71866B),
                      ),
                    )
                  : kosProvider.errorMessage != null && daftarKos.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.wifi_off,
                              size: 50,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              kosProvider.errorMessage!,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: kosProvider.loadKos,
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : daftarKos.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.home_work_outlined,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Belum ada kos yang ditemukan.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: kosProvider.loadKos,
                      color: const Color(0xFF71866B),
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                        itemCount: daftarKos.length,
                        itemBuilder: (context, index) {
                          final kos = daftarKos[index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: KosCard(
                              kos: kos,
                              isFavorite: kosProvider.isFavorite(kos.id),
                              onTap: () => _bukaDetail(kos),
                              onFavoriteTap: () {
                                kosProvider.toggleFavorite(kos.id);
                              },
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),

      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.pushNamed(context, '/add-kos');
              },
              backgroundColor: const Color(0xFF71866B),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Kos'),
            )
          : null,
    );
  }
}
