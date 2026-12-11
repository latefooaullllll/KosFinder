import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'providers/auth_provider.dart';
import 'providers/kos_provider.dart';
import 'providers/settings_provider.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/detail_kos_screen.dart';
import 'screens/form_kos_screen.dart';
import 'screens/favorite_screen.dart';
import 'screens/settings_screen.dart';

import 'models/kos_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Job 12: Inisialisasi Firebase menggunakan konfigurasi platform.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const KosFinderApp());
}

class KosFinderApp extends StatelessWidget {
  const KosFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Job 9: Menghubungkan Provider ke seluruh aplikasi.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..checkAuthStatus(),
        ),
        ChangeNotifierProvider(create: (_) => KosProvider()),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider()..loadSettings(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return MaterialApp(
            title: 'KosFinder',
            debugShowCheckedModeBanner: false,

            // Job 10: Tema aplikasi mengikuti pengaturan pengguna.
            themeMode: settingsProvider.themeMode,

            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.light,
              primaryColor: const Color(0xFF71866B),
              scaffoldBackgroundColor: const Color(0xFFF5F7F2),
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF71866B),
                brightness: Brightness.light,
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFFF5F7F2),
                foregroundColor: Color(0xFF52664F),
                elevation: 0,
              ),
              cardTheme: CardThemeData(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF71866B),
                brightness: Brightness.dark,
              ),
            ),

            // Job 8: Named routes untuk navigasi antarhalaman.
            initialRoute: '/login',

            routes: {
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/home': (context) => const HomeScreen(),
              '/detail': (context) => const DetailKosScreen(),
              '/add-kos': (context) {
                final isAdmin =
                    context.read<AuthProvider>().user?.role == 'admin';

                if (!isAdmin) {
                  return const HomeScreen();
                }

                return const FormKosScreen();
              },

              '/edit-kos': (context) {
                final isAdmin =
                    context.read<AuthProvider>().user?.role == 'admin';

                if (!isAdmin) {
                  return const HomeScreen();
                }

                final kos =
                    ModalRoute.of(context)!.settings.arguments as KosModel;

                return FormKosScreen(key: ValueKey(kos.id));
              },

              '/favorites': (context) => const FavoriteScreen(),
              '/settings': (context) => const SettingsScreen(),
            },
          );
        },
      ),
    );
  }
}
