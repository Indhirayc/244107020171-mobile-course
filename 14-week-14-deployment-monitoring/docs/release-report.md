# Release & Monitoring Report — Campus Notify (Week 14)

Dokumen ini disiapkan sebagai laporan praktikum **Minggu 14: Deployment & Monitoring** untuk aplikasi **Campus Notify**.

## 1. Informasi Kandidat Rilis
- **Nama Aplikasi:** `campus_notify`
- **Versi Kandidat Beta:** `1.2.0+3` (`versionName: 1.2.0`, `versionCode: 3`)
- **Commit Kandidat Rilis:** `3049cbb` (`feat(week-14): prepare beta release`)
- **Jalur Distribusi:** Firebase App Distribution (karena akses tersedia ke Firebase Console `campus-notify-7f567`, tanpa Google Play Console)
- **Konfigurasi Signing:** Debug signing (`signingConfigs.getByName("debug")`) untuk pengujian beta privat

## 2. Pemeriksaan Pra-Rilis
- `dart format --output=none --set-exit-if-changed .`: Lulus (`0` perubahan).
- `flutter analyze --fatal-infos`: Lulus (`No issues found!`).
- `flutter test`: Lulus (**34/34** unit & widget tests).
- Build AAB: `flutter build appbundle --release` — Berhasil (`build/app/outputs/bundle/release/app-release.aab`, ukuran **50.1 MB** / `52,583,131` bytes).
- Build APK: `flutter build apk --release` — Berhasil (`build/app/outputs/flutter-apk/app-release.apk`, ukuran **51.1 MB** / `53,628,943` bytes).

## 3. Distribusi Beta & Pengujian Perangkat
- **Platform:** Firebase App Distribution (`campus-notify-7f567`, app `com.example.campus_notify`).
- **Versi Terdistribusi:** `1.2.0 (3)` (`app-release.apk`), dengan `Invited: 1` tester.
- **Pengujian Manual di Perangkat Android:**
  - Aplikasi berhasil diinstal dari undangan Firebase App Distribution.
  - Login mock authentication berhasil masuk ke `HomePage`.
  - Halaman Pengumuman (`Pengumuman ID: 1`), Debug FCM, dan Asisten AI Kampus berhasil dibuka.
  - Catatan temuan UI: pada layar sempit di halaman Asisten AI Kampus (`07d-beta-ai-chat.png`), judul AppBar tampak sedikit berdempetan dengan ikon kunci.

## 4. Konfigurasi Telemetry (Crashlytics & Analytics)
Konfigurasi telah diterapkan di kode sumber (belum dibuild ulang ke APK dan belum diverifikasi penerimaannya di Firebase Console):
- **Dependensi:** `firebase_crashlytics: ^5.4.1` dan `firebase_analytics: ^12.6.1` ditambahkan pada `pubspec.yaml`.
- **Android Gradle:** Plugin `com.google.firebase.crashlytics` (`3.0.3`) dikonfigurasi pada `android/settings.gradle.kts` dan `android/app/build.gradle.kts`.
- **Error Handler Global (`lib/main.dart`):**
  - `FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;`
  - `PlatformDispatcher.instance.onError` meneruskan error asinkron ke `FirebaseCrashlytics.instance.recordError(..., fatal: true)` dan mengembalikan `true` agar tidak terjadi pelaporan ganda.
- **Event Analytics Non-Sensitif (`lib/core/telemetry_service.dart`, `lib/pages/home_page.dart`):**
  - Event `beta_feature_opened` dengan parameter non-PII `screen_name` dan `feature_name` (`announcement`, `debug_fcm`, `notes`, `ai_chat`), dilindungi guard `Firebase.apps.isNotEmpty` agar unit/widget test tetap berjalan tanpa inisialisasi Firebase penuh.
- **Kontrol Uji Aman (`lib/pages/debug_page.dart`):**
  - Tombol **Uji Event Analytics** (`beta_feature_opened` pada `debug`/`telemetry_check`).
  - Tombol **Uji Non-Fatal Error Crashlytics** (`recordError(..., fatal: false)`).

## 5. Monitoring, Evaluasi, & Keputusan Rilis
- *Belum dilakukan — menunggu build ulang APK/pengujian telemetry di perangkat dan verifikasi di dashboard Firebase Console (Tahap 5).*

## 6. Penggunaan AI & Refleksi
- *Diisi setelah Tahap 5 & 6.*
