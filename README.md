# ☕ CafeNest - Mobile Application

CafeNest adalah aplikasi mobile pemesanan makanan dan minuman (F&B) berbasis Flutter. Aplikasi ini dirancang untuk memberikan pengalaman pemesanan yang mulus (*seamless*), mulai dari melihat katalog produk, mengelola keranjang belanja, hingga proses *checkout* dan riwayat pesanan. Aplikasi ini terintegrasi penuh dengan ekosistem Firebase sebagai *Backend-as-a-Service* (BaaS).

## ✨ Fitur Utama

- **Autentikasi Pengguna:** Mendukung pendaftaran dan login menggunakan Email/Password serta **Google Sign-In**.
- **Katalog Produk:** Menampilkan daftar produk (makanan & minuman) secara dinamis dari database.
- **Manajemen Keranjang (Cart):** Pengguna dapat menambah, mengurangi, atau menghapus item sebelum *checkout*.
- **Checkout & Pembayaran:** Alur pembayaran yang terstruktur dengan integrasi data lokasi pengguna.
- **Riwayat Pesanan:** Pengguna dapat melacak riwayat transaksi yang pernah dilakukan.
- **Manajemen Profil & Produk:** Fitur khusus di halaman profil untuk mengelola data akun serta melakukan operasi CRUD (Create, Read, Update, Delete) pada data produk.

## 🛠️ Tech Stack

- **Framework:** Flutter (Dart)
- **Backend:** Firebase
    - Firebase Authentication (Email & Google)
    - Cloud Firestore (NoSQL Database)
    - Firebase Storage (Image Assets)
- **Key Packages:**
    - `google_sign_in` (Autentikasi Google)
    - `shared_preferences` (Penyimpanan data lokal/sesi)
    - `geolocator` & `geocoding` (Layanan lokasi)
    - `image_picker` (Upload gambar produk/profil)

## 📁 Struktur Direktori

Project ini menggunakan arsitektur pemisahan *logic* dan antarmuka (*UI*) yang modular:

```text
lib/
├── models/           # Cetak biru struktur data (Cart, Order, Product, User)
├── pages/            # Antarmuka UI aplikasi (Screens)
│   ├── auth/         # Login & Register
│   ├── cart/         # Keranjang belanja
│   ├── checkout/     # Halaman pemrosesan pesanan
│   ├── history/      # Riwayat transaksi
│   ├── home/         # Beranda utama & navigasi
│   ├── location/     # Deteksi lokasi pengiriman
│   ├── onboarding/   # Layar perkenalan aplikasi
│   ├── payment/      # Metode pembayaran
│   ├── product/      # Detail produk
│   ├── profile/      # Profil & Form manajemen produk
│   └── splash/       # Splash screen
├── services/         # Logic untuk komunikasi dengan Firebase/API (Auth, Product)
├── theme/            # Konfigurasi warna, tipografi, dan tema aplikasi
├── widgets/          # Komponen UI yang dapat digunakan kembali (Button, TextField, Navbar)
└── main.dart         # Entry point aplikasi
```

## 🚀 Cara Menjalankan Project (Local Setup)

### Prasyarat

- Flutter SDK terinstal (Versi `^3.9.0` atau terbaru).
- Android Studio / VS Code.
- Akun Firebase.

### Langkah-langkah

**1. Clone Repository**

```bash
git clone https://github.com/dwitegarnugrahaputra/serkom-delia.git
cd serkom-delia/serkom-mobile
```

**2. Install Dependencies**

```bash
flutter pub get
```

**3. Konfigurasi Firebase (Android)**

- Pastikan Anda telah memiliki project di Firebase Console.
- File `google-services.json` sudah berada di direktori `android/app/`.
- Jika menggunakan mesin lokal yang berbeda untuk development, pastikan SHA-1 Fingerprint laptop Anda sudah didaftarkan di Firebase Console agar fitur Google Sign-In dapat berfungsi.

**4. Jalankan Aplikasi**

- Pastikan Emulator Android sudah berjalan atau device fisik sudah terhubung via USB Debugging.

```bash
flutter run
```

## 🤝 Kontribusi

Dikelola dan dikembangkan untuk memenuhi standar sertifikasi dan milestone pengembangan aplikasi berbasis Firebase. Seluruh riwayat komit dipelihara pada branch `main`.