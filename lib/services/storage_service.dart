// lib/services/storage_service.dart
// Service layer untuk operasi SharedPreferences (simpan/baca JSON string)
// Menangani: ProfilToko dan KatalogMenu

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profil_toko_model.dart';
import '../models/katalog_menu_model.dart';

class StorageService {
  // Key konstanta untuk SharedPreferences
  static const String _keyProfilToko   = 'profil_toko';
  static const String _keyKatalogMenu  = 'katalog_menu';

  // Singleton instance agar tidak create SharedPreferences berkali-kali
  static SharedPreferences? _prefs;

  /// Inisialisasi SharedPreferences — panggil sekali di main()
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ══════════════════════════════════════════════════════════════
  // PROFIL TOKO
  // ══════════════════════════════════════════════════════════════

  /// Membaca ProfilToko dari JSON local storage.
  /// Jika belum ada, kembalikan nilai default dan simpan.
  static Future<ProfilToko> readProfilToko() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyProfilToko);

    if (jsonString == null || jsonString.isEmpty) {
      final defaultProfil = ProfilToko.defaultValue();
      await saveProfilToko(defaultProfil);
      return defaultProfil;
    }

    try {
      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      return ProfilToko.fromJson(jsonMap);
    } catch (_) {
      final defaultProfil = ProfilToko.defaultValue();
      await saveProfilToko(defaultProfil);
      return defaultProfil;
    }
  }

  /// Menyimpan ProfilToko sebagai JSON string ke SharedPreferences
  static Future<bool> saveProfilToko(ProfilToko profil) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    return prefs.setString(_keyProfilToko, json.encode(profil.toJson()));
  }

  // ══════════════════════════════════════════════════════════════
  // KATALOG MENU
  // ══════════════════════════════════════════════════════════════

  /// Membaca seluruh daftar KatalogMenu dari JSON local storage.
  /// Mengembalikan list kosong jika belum ada data.
  static Future<List<KatalogMenu>> readKatalogMenu() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyKatalogMenu);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList
          .map((e) => KatalogMenu.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Jika data corrupt, reset ke list kosong
      await prefs.remove(_keyKatalogMenu);
      return [];
    }
  }

  /// Menyimpan seluruh daftar KatalogMenu sebagai JSON array string
  static Future<bool> saveKatalogMenu(List<KatalogMenu> katalog) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final jsonString = json.encode(katalog.map((m) => m.toJson()).toList());
    return prefs.setString(_keyKatalogMenu, jsonString);
  }

  /// Menambahkan satu menu baru ke dalam katalog yang sudah ada
  static Future<bool> tambahMenu(KatalogMenu menu) async {
    final katalog = await readKatalogMenu();
    katalog.add(menu);
    return saveKatalogMenu(katalog);
  }

  /// Menghapus menu berdasarkan ID dari katalog
  static Future<bool> hapusMenu(String id) async {
    final katalog = await readKatalogMenu();
    katalog.removeWhere((m) => m.id == id);
    return saveKatalogMenu(katalog);
  }

  /// Memperbarui menu yang sudah ada berdasarkan ID
  static Future<bool> updateMenu(KatalogMenu updatedMenu) async {
    final katalog = await readKatalogMenu();
    final index = katalog.indexWhere((m) => m.id == updatedMenu.id);
    if (index != -1) {
      katalog[index] = updatedMenu;
      return saveKatalogMenu(katalog);
    }
    return false;
  }
}
