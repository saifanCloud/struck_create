// lib/models/profil_toko_model.dart
// Model data Profil Toko yang disimpan sebagai JSON di SharedPreferences

class ProfilToko {
  final String namaToko;
  final String ucapan;

  const ProfilToko({
    required this.namaToko,
    required this.ucapan,
  });

  /// Nilai default saat pertama kali aplikasi dibuka
  factory ProfilToko.defaultValue() {
    return const ProfilToko(
      namaToko: 'Toko Saya',
      ucapan: 'Terima Kasih Sudah Berbelanja!',
    );
  }

  /// Konversi dari JSON Map ke objek ProfilToko
  factory ProfilToko.fromJson(Map<String, dynamic> json) {
    return ProfilToko(
      namaToko: json['nama_toko'] as String? ?? 'Toko Saya',
      ucapan: json['ucapan'] as String? ?? 'Terima Kasih Sudah Berbelanja!',
    );
  }

  /// Konversi dari objek ProfilToko ke JSON Map
  Map<String, dynamic> toJson() {
    return {
      'nama_toko': namaToko,
      'ucapan': ucapan,
    };
  }

  /// Salin dengan nilai baru (immutable update)
  ProfilToko copyWith({String? namaToko, String? ucapan}) {
    return ProfilToko(
      namaToko: namaToko ?? this.namaToko,
      ucapan: ucapan ?? this.ucapan,
    );
  }
}
