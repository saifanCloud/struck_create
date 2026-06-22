// lib/screens/manajemen_menu_screen.dart
// Halaman Manajemen Menu: tambah menu baru ke katalog & hapus menu yang ada

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/katalog_menu_model.dart';
import '../services/storage_service.dart';

class ManajemenMenuScreen extends StatefulWidget {
  /// Callback agar AppShell bisa refresh katalog setelah ada perubahan
  final VoidCallback onKatalogChanged;

  const ManajemenMenuScreen({super.key, required this.onKatalogChanged});

  @override
  State<ManajemenMenuScreen> createState() => _ManajemenMenuScreenState();
}

class _ManajemenMenuScreenState extends State<ManajemenMenuScreen> {
  List<KatalogMenu> _katalog = [];
  bool _isLoading = true;

  // Form controller untuk tambah menu baru
  final _formKey = GlobalKey<FormState>();
  final _namaMenuController = TextEditingController();
  final _hargaController = TextEditingController();
  bool _isSimpan = false;

  final _formatRupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadKatalog();
  }

  @override
  void dispose() {
    _namaMenuController.dispose();
    _hargaController.dispose();
    super.dispose();
  }

  Future<void> _loadKatalog() async {
    setState(() => _isLoading = true);
    final katalog = await StorageService.readKatalogMenu();
    setState(() {
      _katalog = katalog;
      _isLoading = false;
    });
  }

  /// Tampilkan bottom sheet untuk tambah/edit menu
  void _showFormMenuSheet({KatalogMenu? menu}) {
    final bool isEdit = menu != null;
    if (isEdit) {
      _namaMenuController.text = menu.namaMenu;
      _hargaController.text = menu.harga.toString();
    } else {
      _namaMenuController.clear();
      _hargaController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      isEdit ? 'Edit Menu' : 'Tambah Menu Baru',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.grey.shade900,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Field Nama Menu
                    TextFormField(
                      controller: _namaMenuController,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(fontSize: 15),
                      decoration: _inputDecoration(
                        label: 'Nama Menu',
                        hint: 'Contoh: Nasi Goreng Spesial',
                        icon: Icons.restaurant_menu_rounded,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Nama menu tidak boleh kosong';
                        }
                        // Cek duplikat nama, abaikan menu yang sedang diedit
                        final isDuplikat = _katalog.any(
                          (m) => m.id != (menu?.id ?? '') &&
                              m.namaMenu.toLowerCase() == val.trim().toLowerCase(),
                        );
                        if (isDuplikat) {
                          return 'Menu dengan nama ini sudah ada';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Field Harga
                    TextFormField(
                      controller: _hargaController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(fontSize: 15),
                      decoration: _inputDecoration(
                        label: 'Harga (Rp)',
                        hint: '0',
                        icon: Icons.attach_money_rounded,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Masukkan harga';
                        }
                        final harga = int.tryParse(val);
                        if (harga == null || harga <= 0) {
                          return 'Harga harus lebih dari 0';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Tombol Simpan
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isSimpan
                            ? null
                            : () async {
                                if (!_formKey.currentState!.validate()) return;
                                setModalState(() => _isSimpan = true);

                                final namaInput = _namaMenuController.text.trim();
                                final hargaInput = int.parse(_hargaController.text);

                                if (isEdit) {
                                  final menuUpdated = KatalogMenu(
                                    id: menu.id,
                                    namaMenu: namaInput,
                                    harga: hargaInput,
                                  );
                                  await StorageService.updateMenu(menuUpdated);
                                  await _loadKatalog();
                                  widget.onKatalogChanged();

                                  setModalState(() => _isSimpan = false);
                                  if (!context.mounted) return;
                                  Navigator.of(ctx).pop();
                                  _showSnackBar(
                                      '"$namaInput" berhasil diperbarui!');
                                } else {
                                  final menuBaru = KatalogMenu(
                                    id: KatalogMenu.generateId(),
                                    namaMenu: namaInput,
                                    harga: hargaInput,
                                  );
                                  await StorageService.tambahMenu(menuBaru);
                                  await _loadKatalog();
                                  widget.onKatalogChanged();

                                  setModalState(() => _isSimpan = false);
                                  if (!context.mounted) return;
                                  Navigator.of(ctx).pop();
                                  _showSnackBar(
                                      '"$namaInput" berhasil ditambahkan!');
                                }
                              },
                        icon: _isSimpan
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.save_rounded, size: 18),
                        label: Text(
                          _isSimpan ? 'Menyimpan...' : 'SIMPAN MENU',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Konfirmasi hapus menu
  Future<void> _hapusMenu(KatalogMenu menu) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Menu?',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: RichText(
          text: TextSpan(
            style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
            children: [
              const TextSpan(text: 'Menu '),
              TextSpan(
                text: '"${menu.namaMenu}"',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const TextSpan(text: ' akan dihapus dari katalog secara permanen.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Batal',
                style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await StorageService.hapusMenu(menu.id);
      await _loadKatalog();
      widget.onKatalogChanged();
      if (mounted) _showSnackBar('"${menu.namaMenu}" dihapus.', isError: true);
    }
  }

  void _showSnackBar(String pesan, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor:
            isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 20, color: const Color(0xFF1565C0)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Manajemen Menu',
            style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.grey.shade900,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: Colors.grey.shade200),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFormMenuSheet(),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah Menu',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _katalog.isEmpty
              ? _buildEmptyState()
              : _buildMenuList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_rounded, size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Belum Ada Menu',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tekan tombol "Tambah Menu" untuk mulai',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _katalog.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final menu = _katalog[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            onTap: () => _showFormMenuSheet(menu: menu),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: CircleAvatar(
              backgroundColor:
                  const Color(0xFF1565C0).withValues(alpha: 0.1),
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Color(0xFF1565C0),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            title: Text(
              menu.namaMenu,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.grey.shade900,
              ),
            ),
            subtitle: Text(
              _formatRupiah.format(menu.harga),
              style: TextStyle(
                color: const Color(0xFF1565C0),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded,
                      color: Color(0xFF1565C0)),
                  onPressed: () => _showFormMenuSheet(menu: menu),
                  tooltip: 'Edit menu',
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline_rounded,
                      color: Colors.red.shade400),
                  onPressed: () => _hapusMenu(menu),
                  tooltip: 'Hapus menu',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
