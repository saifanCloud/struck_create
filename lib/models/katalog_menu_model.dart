// lib/models/katalog_menu_model.dart
// Model data Katalog Menu Master yang disimpan permanen di SharedPreferences

class KatalogMenu {
  final String id;       // UUID berbasis timestamp
  final String namaMenu;
  final int harga;

  const KatalogMenu({
    required this.id,
    required this.namaMenu,
    required this.harga,
  });

  /// Generate ID unik berbasis timestamp + random suffix
  static String generateId() {
    return '${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Konversi dari JSON Map ke objek KatalogMenu
  factory KatalogMenu.fromJson(Map<String, dynamic> json) {
    return KatalogMenu(
      id: json['id'] as String,
      namaMenu: json['nama_menu'] as String,
      harga: json['harga'] as int,
    );
  }

  /// Konversi dari objek KatalogMenu ke JSON Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_menu': namaMenu,
      'harga': harga,
    };
  }

  /// Salin dengan nilai baru (immutable update)
  KatalogMenu copyWith({String? id, String? namaMenu, int? harga}) {
    return KatalogMenu(
      id: id ?? this.id,
      namaMenu: namaMenu ?? this.namaMenu,
      harga: harga ?? this.harga,
    );
  }
}
