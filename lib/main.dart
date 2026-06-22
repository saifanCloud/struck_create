// lib/main.dart
// Entry point aplikasi Cetak Resi & Struk Belanja
// 100% Offline — menggunakan SharedPreferences untuk JSON local storage

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'services/storage_service.dart';
import 'models/profil_toko_model.dart';
import 'models/katalog_menu_model.dart';
import 'screens/kasir_screen.dart';
import 'screens/pengaturan_screen.dart';

void main() async {
  // Pastikan Flutter binding sudah terinitisasi sebelum async operations
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi locale data untuk format tanggal Bahasa Indonesia (intl)
  await initializeDateFormatting('id_ID', null);

  // Inisialisasi SharedPreferences singleton
  await StorageService.init();

  // Paksa orientasi portrait (ideal untuk app kasir mobile)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Konfigurasi status bar agar kontras dengan Light Theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  // Baca profil toko dan katalog dari local storage
  final profilAwal = await StorageService.readProfilToko();
  final katalogAwal = await StorageService.readKatalogMenu();

  runApp(StruckCreateApp(profilAwal: profilAwal, katalogAwal: katalogAwal));
}

class StruckCreateApp extends StatelessWidget {
  final ProfilToko profilAwal;
  final List<KatalogMenu> katalogAwal;

  const StruckCreateApp({
    super.key,
    required this.profilAwal,
    required this.katalogAwal,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cetak Resi & Struk Belanja',
      debugShowCheckedModeBanner: false,
      theme: _buildLightTheme(),
      home: AppShell(profilAwal: profilAwal, katalogAwal: katalogAwal),
    );
  }

  /// Tema aplikasi LIGHT MODE — kontras tinggi, bersih, profesional
  ThemeData _buildLightTheme() {
    const primaryColor = Color(0xFF1565C0);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        primary: primaryColor,
        secondary: const Color(0xFF00897B),
        surface: Colors.white,
        error: const Color(0xFFD32F2F),
      ),
      scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF1A1A2E),
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Color(0x1A000000),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          color: Color(0xFF1A1A2E),
          fontSize: 18,
          fontWeight: FontWeight.w800,
          fontFamily: 'Roboto',
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD32F2F)),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      fontFamily: 'Roboto',
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// APP SHELL — Root widget dengan Bottom Navigation Bar
// ══════════════════════════════════════════════════════════════════════════════

class AppShell extends StatefulWidget {
  final ProfilToko profilAwal;
  final List<KatalogMenu> katalogAwal;

  const AppShell({
    super.key,
    required this.profilAwal,
    required this.katalogAwal,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  late ProfilToko _profil;
  late List<KatalogMenu> _katalog;

  @override
  void initState() {
    super.initState();
    _profil = widget.profilAwal;
    _katalog = widget.katalogAwal;
  }

  /// Refresh profil toko dari storage (dipanggil setelah simpan di Pengaturan)
  Future<void> _refreshProfil() async {
    final profil = await StorageService.readProfilToko();
    if (mounted) {
      setState(() => _profil = profil);
    }
  }

  /// Refresh katalog menu dari storage (dipanggil setelah tambah/hapus di ManajemenMenu)
  Future<void> _refreshKatalog() async {
    final katalog = await StorageService.readKatalogMenu();
    if (mounted) {
      setState(() => _katalog = katalog);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.receipt_long_rounded,
                  size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _selectedIndex == 0 ? 'Dashboard Kasir' : 'Pengaturan',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800),
                ),
                Text(
                  _profil.namaToko,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (_selectedIndex == 0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(Icons.menu_book_rounded,
                        size: 14, color: theme.colorScheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      '${_katalog.length} menu',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200),
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Tab 0: Dashboard Kasir
          KasirScreen(
            profil: _profil,
            katalog: _katalog,
          ),
          // Tab 1: Pengaturan
          PengaturanScreen(
            profil: _profil,
            onProfilChanged: _refreshProfil,
            onKatalogChanged: _refreshKatalog,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: const Color(0xFF1565C0),
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 11,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.point_of_sale_outlined),
              activeIcon: Icon(Icons.point_of_sale_rounded),
              label: 'Kasir',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings_rounded),
              label: 'Pengaturan',
            ),
          ],
        ),
      ),
    );
  }
}
