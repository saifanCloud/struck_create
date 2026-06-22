// lib/services/pdf_service.dart
// Service layer untuk generate dokumen PDF struk belanja menggunakan package 'pdf'
// dan menampilkan print preview menggunakan package 'printing'
// Menggunakan font bawaan (pw.Font.courier) agar mendukung karakter ASCII standard
// Untuk karakter Indonesia (aksara latin biasa) sudah tercakup tanpa font TTF eksternal

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/profil_toko_model.dart';
import '../models/item_transaksi_model.dart';

class PdfService {
  /// Lebar kertas thermal 80mm dalam points (1 mm = 2.8346 pt)
  static const double _lebarKertas80mm = 226.77;

  /// Formatter mata uang Rupiah
  static final NumberFormat _formatRupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Formatter tanggal dan jam dalam Bahasa Indonesia
  static final DateFormat _formatTanggal =
      DateFormat('dd/MM/yyyy', 'id_ID');
  static final DateFormat _formatJam = DateFormat('HH:mm:ss', 'id_ID');

  /// Generate PDF struk dan langsung tampilkan print preview sistem
  static Future<void> cetakStruk({
    required BuildContext context,
    required ProfilToko profil,
    required List<ItemTransaksi> items,
  }) async {
    final int grandTotal = items.fold(0, (sum, item) => sum + item.totalHarga);
    final now = DateTime.now();
    final tanggal = _formatTanggal.format(now);
    final jam = _formatJam.format(now);

    // Gunakan font Courier bawaan pdf package — support ASCII Latin penuh
    final fontNormal = pw.Font.courier();
    final fontBold = pw.Font.courierBold();
    final fontItalic = pw.Font.courierOblique();

    await Printing.layoutPdf(
      name:
          'Struk_${profil.namaToko}_${DateFormat('yyyyMMdd_HHmmss').format(now)}',
      onLayout: (PdfPageFormat format) async {
        final doc = pw.Document(
          title: 'Struk Belanja - ${profil.namaToko}',
          author: profil.namaToko,
        );

        // Tinggi halaman dinamis berdasarkan jumlah item
        final tinggiHalaman = 110.0 + (items.length * 28.0) + 90.0;

        doc.addPage(
          pw.Page(
            pageFormat: PdfPageFormat(
              _lebarKertas80mm,
              tinggiHalaman,
              marginAll: 10,
            ),
            build: (pw.Context ctx) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  // ── HEADER ──────────────────────────────────────────────
                  pw.Center(
                    child: pw.Text(
                      _sanitize(profil.namaToko.toUpperCase()),
                      style: pw.TextStyle(
                        font: fontBold,
                        fontSize: 13,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 3),
                  _garisLurus(),
                  pw.SizedBox(height: 3),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Tanggal: $tanggal',
                        style: pw.TextStyle(font: fontNormal, fontSize: 7.5),
                      ),
                      pw.Text(
                        'Pukul: $jam',
                        style: pw.TextStyle(font: fontNormal, fontSize: 7.5),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 4),
                  _garisPutus(),
                  pw.SizedBox(height: 4),

                  // Header kolom
                  pw.Row(
                    children: [
                      pw.Expanded(
                        flex: 5,
                        child: pw.Text(
                          'ITEM',
                          style: pw.TextStyle(
                              font: fontBold, fontSize: 7),
                        ),
                      ),
                      pw.Expanded(
                        flex: 4,
                        child: pw.Center(
                          child: pw.Text(
                            'QTY x HARGA',
                            style: pw.TextStyle(
                                font: fontBold, fontSize: 7),
                          ),
                        ),
                      ),
                      pw.Expanded(
                        flex: 3,
                        child: pw.Align(
                          alignment: pw.Alignment.centerRight,
                          child: pw.Text(
                            'SUBTOTAL',
                            style: pw.TextStyle(
                                font: fontBold, fontSize: 7),
                          ),
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 3),
                  _garisPutus(),
                  pw.SizedBox(height: 4),

                  // ── BODY: Daftar Item ────────────────────────────────────
                  ...items.map((item) => _buildItemRow(item, fontNormal, fontBold)),

                  pw.SizedBox(height: 4),
                  _garisPutus(),
                  pw.SizedBox(height: 4),

                  // ── FOOTER: Total ────────────────────────────────────────
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'TOTAL',
                        style: pw.TextStyle(
                            font: fontBold, fontSize: 10),
                      ),
                      pw.Text(
                        _formatRupiah.format(grandTotal),
                        style: pw.TextStyle(
                            font: fontBold, fontSize: 10),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 4),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        '${items.length} item(s)',
                        style: pw.TextStyle(font: fontNormal, fontSize: 7),
                      ),
                      pw.Text(
                        'LUNAS',
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: 7,
                          color: PdfColors.green700,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 8),
                  _garisLurus(),
                  pw.SizedBox(height: 8),
                  pw.Center(
                    child: pw.Text(
                      _sanitize(profil.ucapan),
                      style: pw.TextStyle(
                        font: fontItalic,
                        fontSize: 8,
                      ),
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  _garisPutus(),
                ],
              );
            },
          ),
        );

        return doc.save();
      },
    );
  }

  /// Sanitize string: hapus karakter non-ASCII agar aman di Courier font
  /// Karakter latin dasar (a-z, A-Z, 0-9, spasi, tanda baca umum) tetap aman
  static String _sanitize(String input) {
    // Ganti karakter umum Indonesia yang mungkin bermasalah
    return input
        .replaceAll('\u2019', "'")  // Right single quotation
        .replaceAll('\u2018', "'")  // Left single quotation
        .replaceAll('\u201C', '"')  // Left double quotation
        .replaceAll('\u201D', '"')  // Right double quotation
        .replaceAll('\u2013', '-')  // En dash
        .replaceAll('\u2014', '-'); // Em dash
  }

  /// Baris item di tabel struk
  static pw.Widget _buildItemRow(
      ItemTransaksi item, pw.Font fontNormal, pw.Font fontBold) {
    final fmt = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Baris 1: Nama menu
          pw.Text(
            _sanitize(item.namaMenu),
            style: pw.TextStyle(font: fontBold, fontSize: 7.5),
          ),
          // Baris 2: qty x harga = subtotal
          pw.Row(
            children: [
              pw.Expanded(
                child: pw.Text(
                  '  ${item.jumlah} x ${fmt.format(item.harga)}',
                  style: pw.TextStyle(font: fontNormal, fontSize: 7),
                ),
              ),
              pw.Text(
                fmt.format(item.totalHarga),
                style: pw.TextStyle(font: fontBold, fontSize: 7),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _garisLurus() =>
      pw.Divider(thickness: 0.8, color: PdfColors.black);

  static pw.Widget _garisPutus() {
    return pw.CustomPaint(
      size: const PdfPoint(double.infinity, 4),
      painter: (canvas, size) {
        const dashWidth = 3.0;
        const dashSpace = 2.0;
        double x = 0;
        canvas.setStrokeColor(PdfColors.black);
        canvas.setLineWidth(0.5);
        while (x < size.x) {
          canvas.moveTo(x, size.y / 2);
          canvas.lineTo(x + dashWidth, size.y / 2);
          canvas.strokePath();
          x += dashWidth + dashSpace;
        }
      },
    );
  }
}
