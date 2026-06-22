// lib/widgets/katalog_menu_card.dart
// Card menu di GridView Kasir — menampilkan Nama, Harga, dan tombol "+" besar

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/katalog_menu_model.dart';

class KatalogMenuCard extends StatelessWidget {
  final KatalogMenu menu;
  final int jumlahDiKeranjang; // 0 jika belum ada di keranjang
  final VoidCallback onTambah;

  const KatalogMenuCard({
    super.key,
    required this.menu,
    required this.jumlahDiKeranjang,
    required this.onTambah,
  });

  @override
  Widget build(BuildContext context) {
    final formatRupiah = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final bool sudahDiKeranjang = jumlahDiKeranjang > 0;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: sudahDiKeranjang ? 3 : 1,
      shadowColor: sudahDiKeranjang
          ? colorScheme.primary.withValues(alpha: 0.25)
          : Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: sudahDiKeranjang
            ? BorderSide(color: colorScheme.primary, width: 2)
            : BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: onTambah,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge qty jika sudah di keranjang
              if (sudahDiKeranjang)
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$jumlahDiKeranjang',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 4),

              const Spacer(),

              // Nama menu
              Text(
                menu.namaMenu,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade900,
                  height: 1.25,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Harga
              Text(
                formatRupiah.format(menu.harga),
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              // Tombol "+" besar
              SizedBox(
                width: double.infinity,
                height: 36,
                child: ElevatedButton.icon(
                  onPressed: onTambah,
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text(
                    'Tambah',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: sudahDiKeranjang
                        ? colorScheme.primary
                        : colorScheme.primaryContainer,
                    foregroundColor: sudahDiKeranjang
                        ? Colors.white
                        : colorScheme.onPrimaryContainer,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
