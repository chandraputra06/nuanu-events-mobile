# Onboard Mobile

Aplikasi mobile Flutter untuk manajemen event Nuanu dengan fitur onboarding, autentikasi berbasis token, dan CRUD event.

## Fitur Utama

- **Welcome Screen**: Layar pembuka dengan navigasi `pushReplacement` ke `AuthGate`.
- **Autentikasi & Manajemen Sesi**:
  - Login, logout, dan pemulihan sesi otomatis melalui `AuthGate`.
  - Penyimpanan access token & refresh token aman menggunakan `flutter_secure_storage`.
  - Refresh token otomatis saat `401 Unauthorized` dan deteksi sesi kedaluwarsa melalui Dio `QueuedInterceptor`.
- **Manajemen Event (CRUD)**:
  - Daftar event dengan pencarian kategori (*debounced*), filter status (`Draft`, `Published`, `Cancelled`), dan *pull-to-refresh*.
  - Tambah dan edit event lengkap dengan pemilihan tanggal/waktu serta upload gambar poster.
  - Hapus event dengan dialog konfirmasi.

## Tech Stack

- **Flutter & Dart** (`sdk: ^3.14.0`)
- **State Management**: `flutter_riverpod`
- **Networking**: `dio`
- **Secure Storage**: `flutter_secure_storage`
- **Media & UI**: `image_picker`, `google_fonts`, `material_ui`

## Struktur Folder

```text
lib/
├── core/
│   ├── constants/   # Konfigurasi endpoint & API origin
│   ├── network/     # Dio client, AuthInterceptor, dan error handling
│   ├── storage/     # SecureTokenStorage
│   ├── theme/       # Warna & tema aplikasi
│   ├── utils/       # Formatter utilitas
│   ├── widgets/     # Komponen UI bersama (PrimaryButton, MessageBanner)
│   └── providers.dart
├── features/
│   ├── welcome/     # WelcomeScreen
│   ├── auth/        # AuthGate, LoginScreen, AuthRepository, AuthNotifier
│   └── events/      # EventListScreen, EventFormScreen, EventRepository, widgets
└── main.dart
```

## Cara Menjalankan

1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Jalankan aplikasi (default API origin: `http://localhost:8080`):
   ```bash
   flutter run
   ```

   Untuk mengarahkan ke server/IP lain (misalnya Android emulator atau staging), gunakan `--dart-define`:
   ```bash
   flutter run --dart-define=API_ORIGIN=http://10.0.2.2:8080
   ```

3. Jalankan unit/widget test:
   ```bash
   flutter test
   ```
