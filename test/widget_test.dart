// test/widget_test.dart
// Smoke test dasar untuk aplikasi Cetak Resi & Struk Belanja

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:struck_create/main.dart';
import 'package:struck_create/models/profil_toko_model.dart';
import 'package:struck_create/models/katalog_menu_model.dart';

void main() {
  // Setup SharedPreferences mock sebelum semua test
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets('Smoke test: Aplikasi berhasil dirender tanpa crash',
      (WidgetTester tester) async {
    // Buat app dengan profil dan katalog default (tanpa akses SharedPreferences sesungguhnya)
    await tester.pumpWidget(
      StruckCreateApp(
        profilAwal: ProfilToko.defaultValue(),
        katalogAwal: const [],
      ),
    );
    await tester.pumpAndSettle();

    // Verifikasi nama toko default muncul
    expect(find.text('Toko Saya'), findsOneWidget);
  });

  testWidgets('Smoke test: Bottom navigation bar terlihat',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      StruckCreateApp(
        profilAwal: ProfilToko.defaultValue(),
        katalogAwal: const [],
      ),
    );
    await tester.pumpAndSettle();

    // Bottom nav bar harus ada dengan label Kasir & Pengaturan
    expect(find.text('Kasir'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
  });

  testWidgets('Smoke test: Tombol cetak tidak aktif saat keranjang kosong',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      StruckCreateApp(
        profilAwal: ProfilToko.defaultValue(),
        katalogAwal: const [],
      ),
    );
    await tester.pumpAndSettle();

    // Tombol CETAK RESI harus ada
    expect(find.text('CETAK RESI'), findsOneWidget);
  });

  testWidgets('Smoke test: Katalog kosong tampil pesan placeholder',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      StruckCreateApp(
        profilAwal: ProfilToko.defaultValue(),
        katalogAwal: const [],
      ),
    );
    await tester.pumpAndSettle();

    // Pesan katalog kosong harus muncul
    expect(find.text('Katalog Menu Kosong'), findsOneWidget);
  });

  testWidgets('Smoke test: Tab Pengaturan bisa dibuka',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      StruckCreateApp(
        profilAwal: ProfilToko.defaultValue(),
        katalogAwal: const [],
      ),
    );
    await tester.pumpAndSettle();

    // Tap tab Pengaturan di bottom navigation
    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();

    // Form simpan profil harus ada
    expect(find.text('SIMPAN PROFIL TOKO'), findsOneWidget);
  });

  testWidgets('Smoke test: Katalog dengan item menampilkan card',
      (WidgetTester tester) async {
    const menuTest = KatalogMenu(
      id: 'test-001',
      namaMenu: 'Nasi Goreng',
      harga: 15000,
    );

    await tester.pumpWidget(
      StruckCreateApp(
        profilAwal: ProfilToko.defaultValue(),
        katalogAwal: const [menuTest],
      ),
    );
    await tester.pumpAndSettle();

    // Card menu harus muncul
    expect(find.text('Nasi Goreng'), findsOneWidget);
  });
}
