// lib/screens/kasir_screen.dart
// Dashboard Kasir: GridView Katalog Menu + Daftar Keranjang + Sticky Bottom Bar
// Layout responsif: Column dengan 3 bagian (katalog / keranjang / total+cetak)
// CATATAN: Widget ini adalah child dari AppShell (sudah ada Scaffold di atas)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/katalog_menu_model.dart';
import '../models/item_transaksi_model.dart';
import '../models/profil_toko_model.dart';
import '../services/pdf_service.dart';
import '../widgets/katalog_menu_card.dart';

class KasirScreen extends StatefulWidget {
  final ProfilToko profil;
  final List<KatalogMenu> katalog;

  const KasirScreen({
    super.key,
    required this.profil,
    required this.katalog,
  });

  @override
  State<KasirScreen> createState() => _KasirScreenState();
}

class _KasirScreenState extends State<KasirScreen> {
  // ─── Keranjang Transaksi Aktif (in-memory) ──────────────────────────────
  final List<ItemTransaksi> _keranjang = [];

  // ─── Loading saat generate PDF ──────────────────────────────────────────
  bool _isCetak = false;

  // ─── Format Rupiah ───────────────────────────────────────────────────────
  final _formatRupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // ─── Computed: Grand Total ───────────────────────────────────────────────
  int get _grandTotal =>
      _keranjang.fold(0, (sum, item) => sum + item.totalHarga);

  // ─── Jumlah item tertentu di keranjang (untuk badge di card) ────────────
  int _jumlahDiKeranjang(String idMenu) {
    final idx = _keranjang.indexWhere((i) => i.idMenu == idMenu);
    return idx == -1 ? 0 : _keranjang[idx].jumlah;
  }

  // ─── Aksi: Tambah/increment menu ke keranjang ───────────────────────────
  void _tambahKeKeranjang(KatalogMenu menu) {
    setState(() {
      final idx = _keranjang.indexWhere((i) => i.idMenu == menu.id);
      if (idx == -1) {
        // Belum ada → tambah item baru dengan jumlah = 1
        _keranjang.add(ItemTransaksi(
          idMenu: menu.id,
          namaMenu: menu.namaMenu,
          harga: menu.harga,
          jumlah: 1,
        ));
      } else {
        // Sudah ada → increment jumlah
        _keranjang[idx] = _keranjang[idx].copyWith(
          jumlah: _keranjang[idx].jumlah + 1,
        );
      }
    });
    HapticFeedback.lightImpact();
  }

  // ─── Aksi: Kurangi/decrement jumlah item di keranjang ───────────────────
  void _kurangiDariKeranjang(String idMenu) {
    setState(() {
      final idx = _keranjang.indexWhere((i) => i.idMenu == idMenu);
      if (idx == -1) return;

      final jumlahSekarang = _keranjang[idx].jumlah;
      if (jumlahSekarang <= 1) {
        // Jika jumlah sudah 1, hapus dari keranjang
        _keranjang.removeAt(idx);
      } else {
        _keranjang[idx] = _keranjang[idx].copyWith(
          jumlah: jumlahSekarang - 1,
        );
      }
    });
    HapticFeedback.selectionClick();
  }

  // ─── Aksi: Hapus item langsung dari keranjang ────────────────────────────
  void _hapusItem(String idMenu) {
    setState(() => _keranjang.removeWhere((i) => i.idMenu == idMenu));
    HapticFeedback.mediumImpact();
  }

  // ─── Aksi: Cetak Struk PDF ───────────────────────────────────────────────
  Future<void> _cetakStruk() async {
    if (_keranjang.isEmpty) {
      _showSnackBar(
        'Keranjang masih kosong! Pilih menu terlebih dahulu.',
        isError: true,
      );
      return;
    }

    setState(() => _isCetak = true);

    try {
      await PdfService.cetakStruk(
        context: context,
        profil: widget.profil,
        items: List.from(_keranjang),
      );

      if (mounted) {
        setState(() {
          _keranjang.clear();
          _isCetak = false;
        });
        _showSnackBar('Struk berhasil dicetak! Keranjang telah direset.');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isCetak = false);
        _showSnackBar('Gagal generate PDF: $e', isError: true);
      }
    }
  }

  void _showSnackBar(String pesan, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final katalog = widget.katalog;

    return Column(
      children: [
        // ═══════════════════════════════════════════════════════════
        // BAGIAN ATAS: GridView Katalog Menu
        // ═══════════════════════════════════════════════════════════
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Label section
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    Icon(Icons.grid_view_rounded,
                        size: 16, color: theme.colorScheme.primary),
                    const SizedBox(width: 6),
                    Text(
                      'Katalog Menu (${katalog.length})',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: katalog.isEmpty
                    ? _buildEmptyKatalog(theme)
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 0.7,
                        ),
                        itemCount: katalog.length,
                        itemBuilder: (context, index) {
                          final menu = katalog[index];
                          return KatalogMenuCard(
                            menu: menu,
                            jumlahDiKeranjang: _jumlahDiKeranjang(menu.id),
                            onTambah: () => _tambahKeKeranjang(menu),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),

        // ═══════════════════════════════════════════════════════════
        // DIVIDER: Pemisah Katalog & Keranjang
        // ═══════════════════════════════════════════════════════════
        Container(
          color: Colors.grey.shade50,
          child: Column(
            children: [
              const Divider(height: 1, thickness: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shopping_cart_rounded,
                            size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: 6),
                        Text(
                          'Keranjang (${_keranjang.length} item)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    if (_keranjang.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => setState(() => _keranjang.clear()),
                        icon: const Icon(Icons.clear_all_rounded, size: 14),
                        label: const Text('Kosongkan'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red.shade600,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1),
            ],
          ),
        ),

        // ═══════════════════════════════════════════════════════════
        // BAGIAN TENGAH: Daftar Keranjang
        // ═══════════════════════════════════════════════════════════
        Expanded(
          flex: 4,
          child: _keranjang.isEmpty
              ? _buildEmptyKeranjang()
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  itemCount: _keranjang.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    return _buildKeranjangItem(_keranjang[index], theme);
                  },
                ),
        ),

        // ═══════════════════════════════════════════════════════════
        // STICKY BOTTOM BAR: Total + Tombol Cetak
        // ═══════════════════════════════════════════════════════════
        _buildBottomBar(theme),
      ],
    );
  }

  // ─── Widget: Katalog Kosong ────────────────────────────────────────────
  Widget _buildEmptyKatalog(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.menu_book_rounded,
                size: 38, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 12),
          Text(
            'Katalog Menu Kosong',
            style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 15,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Tambahkan menu di tab Pengaturan',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ─── Widget: Keranjang Kosong ──────────────────────────────────────────
  Widget _buildEmptyKeranjang() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined,
              size: 36, color: Colors.grey.shade300),
          const SizedBox(height: 8),
          Text(
            'Belum ada pesanan',
            style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 13,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ─── Widget: Satu Item Keranjang ───────────────────────────────────────
  Widget _buildKeranjangItem(ItemTransaksi item, ThemeData theme) {
    return Dismissible(
      key: Key(item.idMenu),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline_rounded, color: Colors.red.shade400),
      ),
      onDismissed: (_) => _hapusItem(item.idMenu),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            // Nama & harga satuan
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.namaMenu,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade900,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatRupiah.format(item.harga),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),

            // Kontrol qty: − [n] +
            Row(
              children: [
                // Tombol Kurangi (−)
                _qtyButton(
                  icon: Icons.remove_rounded,
                  color: Colors.red.shade400,
                  bgColor: Colors.red.shade50,
                  onTap: () => _kurangiDariKeranjang(item.idMenu),
                ),
                Container(
                  width: 36,
                  alignment: Alignment.center,
                  child: Text(
                    '${item.jumlah}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey.shade900,
                    ),
                  ),
                ),
                // Tombol Tambah (+)
                _qtyButton(
                  icon: Icons.add_rounded,
                  color: theme.colorScheme.primary,
                  bgColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                  onTap: () {
                    final menu = widget.katalog
                        .firstWhere((m) => m.id == item.idMenu,
                            orElse: () => KatalogMenu(
                                id: item.idMenu,
                                namaMenu: item.namaMenu,
                                harga: item.harga));
                    _tambahKeKeranjang(menu);
                  },
                ),
              ],
            ),

            const SizedBox(width: 10),

            // Subtotal
            SizedBox(
              width: 80,
              child: Text(
                _formatRupiah.format(item.totalHarga),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper: tombol bulat untuk qty + / −
  Widget _qtyButton({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }

  // ─── Widget: Sticky Bottom Bar ─────────────────────────────────────────
  Widget _buildBottomBar(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      child: Row(
        children: [
          // Total
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'TOTAL BAYAR',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatRupiah.format(_grandTotal),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Colors.grey.shade900,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Tombol Cetak
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed:
                  (_isCetak || _keranjang.isEmpty) ? null : _cetakStruk,
              icon: _isCetak
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.print_rounded, size: 20),
              label: Text(
                _isCetak ? 'PROSES...' : 'CETAK RESI',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                disabledForegroundColor: Colors.grey.shade500,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
