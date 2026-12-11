// Job 4, Job 5, Job 6, Job 8, Job 9, dan Job 10
// Halaman pengaturan aplikasi KosFinder.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<SettingsProvider>().loadSettings();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final authProvider = context.watch<AuthProvider>();
    final pengguna = authProvider.user;

    final isDarkMode = settingsProvider.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pengaturan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF52664F),
          ),
        ),
        backgroundColor: const Color(0xFFF5F7F2),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF52664F)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Informasi akun pengguna.
            const Text(
              'Informasi Akun',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF52664F),
              ),
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFFDCE7D8),
                      child: Icon(
                        Icons.person,
                        size: 32,
                        color: Color(0xFF52664F),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pengguna?.nama ?? 'Pengguna KosFinder',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pengguna?.email ?? 'Email tidak tersedia',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Pengaturan tampilan aplikasi.
            const Text(
              'Tampilan Aplikasi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF52664F),
              ),
            ),
            const SizedBox(height: 12),

            Card(
              child: SwitchListTile(
                secondary: Icon(
                  isDarkMode
                      ? Icons.dark_mode_outlined
                      : Icons.light_mode_outlined,
                  color: const Color(0xFF71866B),
                ),
                title: const Text('Mode Gelap'),
                subtitle: Text(
                  isDarkMode
                      ? 'Tema gelap sedang digunakan'
                      : 'Tema terang sedang digunakan',
                ),
                value: isDarkMode,
                activeThumbColor: const Color(0xFF71866B),
                onChanged: (value) {
                  settingsProvider.toggleTheme(value);
                },
              ),
            ),
            const SizedBox(height: 28),

            // Informasi aplikasi.
            const Text(
              'Tentang Aplikasi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF52664F),
              ),
            ),
            const SizedBox(height: 12),

            const Card(
              child: ListTile(
                leading: Icon(
                  Icons.home_work_outlined,
                  color: Color(0xFF71866B),
                ),
                title: Text('KosFinder'),
                subtitle: Text('Aplikasi pencarian kos sekitar kampus.'),
              ),
            ),

            const Card(
              child: ListTile(
                leading: Icon(Icons.info_outline, color: Color(0xFF71866B)),
                title: Text('Versi Aplikasi'),
                subtitle: Text('1.0.0'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
