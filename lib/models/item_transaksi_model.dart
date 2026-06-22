// lib/models/item_transaksi_model.dart
// Model data Item Transaksi yang disimpan sementara di memori (List dinamis)
// idMenu digunakan untuk mendeteksi duplikat saat item ditambah dari katalog

class ItemTransaksi {
  final String idMenu;   // Referensi ke KatalogMenu.id
  final String namaMenu;
  final int harga;
  final int jumlah;

  const ItemTransaksi({
    required this.idMenu,
    required this.namaMenu,
    required this.harga,
    required this.jumlah,
  });

  /// Total harga dihitung secara computed (harga x jumlah)
  int get totalHarga => harga * jumlah;

  /// Konversi dari JSON Map ke objek ItemTransaksi
  factory ItemTransaksi.fromJson(Map<String, dynamic> json) {
    return ItemTransaksi(
      idMenu: json['id_menu'] as String,
      namaMenu: json['nama_menu'] as String,
      harga: json['harga'] as int,
      jumlah: json['jumlah'] as int,
    );
  }

  /// Konversi dari objek ItemTransaksi ke JSON Map
  Map<String, dynamic> toJson() {
    return {
      'id_menu': idMenu,
      'nama_menu': namaMenu,
      'harga': harga,
      'jumlah': jumlah,
      'total_harga': totalHarga,
    };
  }

  /// Salin dengan nilai baru (immutable update — terutama untuk ubah jumlah)
  ItemTransaksi copyWith({
    String? idMenu,
    String? namaMenu,
    int? harga,
    int? jumlah,
  }) {
    return ItemTransaksi(
      idMenu: idMenu ?? this.idMenu,
      namaMenu: namaMenu ?? this.namaMenu,
      harga: harga ?? this.harga,
      jumlah: jumlah ?? this.jumlah,
    );
  }
}
