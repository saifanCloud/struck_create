# Receipt & Shopping Invoice Printer App

## Project Structure

```
struck_create/
├── android/
│   └── app/src/main/AndroidManifest.xml   ← INTERNET + PDF sharing permissions
├── lib/
│   ├── main.dart                           ← Entry point + Dark mode theme
│   ├── models/
│   │   ├── profil_toko_model.dart          ← ProfilToko model + fromJson/toJson
│   │   └── item_transaksi_model.dart       ← ItemTransaksi model + totalHarga
│   ├── services/
│   │   ├── storage_service.dart            ← SharedPreferences CRUD (JSON)
│   │   └── pdf_service.dart                ← Generate PDF + Printing.layoutPdf
│   ├── screens/
│   │   ├── kasir_screen.dart               ← Main Cashier Screen (StatefulWidget)
│   │   └── pengaturan_screen.dart          ← Shop Settings Screen
│   └── widgets/
│       └── item_keranjang_card.dart        ← Shopping cart item card widget
└── pubspec.yaml                            ← Dependencies
```

## How to Run

```bash
flutter pub get
flutter run
```

## Features

- ✅ **Store Profile Storage**: Saved locally in SharedPreferences (JSON) — 100% offline.
- ✅ **First-time Configuration**: Defaults to "Toko Saya" (My Shop) on the first launch.
- ✅ **Customizable Settings**: Persistent configuration for shop name and thank-you messages.
- ✅ **Cashier Form**: Input for Menu Name, Price, and dynamic Qty Counter (+ / -).
- ✅ **Dynamic Shopping Cart**: Real-time running total calculation.
- ✅ **Cart Management**: Delete items individually or clear the entire cart.
- ✅ **On-the-fly PDF Generation**: Generates thermal receipt PDFs (58mm / 80mm).
- ✅ **Native System Print Preview**: Easy Bluetooth printer setup and direct sharing to WhatsApp.
- ✅ **Receipt Layout**: Structured layout featuring Header → Item Table → Total → Thank-you message (italicized).
- ✅ **Visual Dividers**: Dashed lines separating various receipt sections.
- ✅ **Localized Date & Time**: Formatted in Indonesian style (`intl` package).
- ✅ **Currency Formatting**: Formatted in Rupiah (e.g., Rp 15,000).
- ✅ **Auto-Reset Cart**: Automatically clears the cart once the receipt is successfully generated/printed.
- ✅ **Haptic Feedback**: Subtle vibration feedback on user interactions.
- ✅ **Premium UI**: Modern dark mode interface design.

