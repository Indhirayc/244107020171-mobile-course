# Release & Monitoring Report — Campus Notify (Week 14)

Laporan ini mendokumentasikan hasil aktual **Minggu 14: Deployment & Monitoring** pada proyek `14-week-14-deployment-monitoring/` (`campus_notify`).

---

## 1. Informasi Kandidat Rilis

| Item | Kandidat Beta Awal (`1.2.0+3`) | Kandidat Telemetry (`1.2.0+4`) |
|---|---|---|
| **Nama Aplikasi** | `campus_notify` | `campus_notify` |
| **Application ID** | `com.example.campus_notify` | `com.example.campus_notify` |
| **Versi / Build** | `1.2.0+3` (`versionName: 1.2.0`, `versionCode: 3`) | `1.2.0+4` (`versionName: 1.2.0`, `versionCode: 4`) |
| **Commit** | `3049cbb` (`feat(week-14): prepare beta release`) | `d4ddd90` (`chore(week-14): prepare telemetry beta build`) |
| **Jalur Distribusi** | Firebase App Distribution (`campus-notify-7f567`) | Firebase App Distribution (`campus-notify-7f567`) |
| **Signing** | Debug signing (`signingConfigs.getByName("debug")`) | Debug signing (`signingConfigs.getByName("debug")`) |

> **Catatan Keterbatasan Jalur Distribusi:** Akun **Google Play Console** tidak tersedia, sehingga distribusi beta dilakukan secara privat melalui **Firebase App Distribution** menggunakan file **APK**. File **AAB** tetap dibangun dan diverifikasi sebagai artefak kandidat rilis.

---

## 2. Pemeriksaan Pra-Rilis & Build

### A. Verifikasi Kualitas Kode
- `dart format --output=none --set-exit-if-changed .`: **Lulus** (`0` perubahan).
- `flutter analyze --fatal-infos`: **Lulus** (`No issues found!`).
- `flutter test`: **Lulus** (**34/34** unit & widget test berhasil).

### B. Hasil Build Artefak
1. **Android App Bundle (`1.2.0+3`):**
   - Perintah: `flutter build appbundle --release`
   - Lokasi: `build/app/outputs/bundle/release/app-release.aab`
   - Ukuran: **50.1 MB** (`52,583,131` bytes) — bukti di `screenshots/05-aab-build.png`.
2. **Android APK (`1.2.0+3`):**
   - Perintah: `flutter build apk --release`
   - Lokasi: `build/app/outputs/flutter-apk/app-release.apk`
   - Ukuran: **51.1 MB** (`53,628,943` bytes).
3. **Android APK Telemetry (`1.2.0+4`):**
   - Perintah: `flutter build apk --release`
   - Lokasi: `build/app/outputs/flutter-apk/app-release.apk` (diverifikasi melalui `output-metadata.json`: `versionCode: 4`, `versionName: 1.2.0`).
   - Ukuran: **51.8 MB** (`54,275,685` bytes).

---

## 3. Distribusi Beta & Pengujian Perangkat

### A. Distribusi Firebase App Distribution
- **Rilis `1.2.0 (3)`:** Diunggah manual ke Firebase App Distribution (`campus-notify-7f567`), dilengkapi release notes, dan didistribusikan ke 1 tester (`Invited: 1`). Undangan email diterima dan aplikasi berhasil dipasang di perangkat Android (`06-internal-distribution.png`, `06d-tester-invitation-email.png`, `07-beta-installation.png`).
- **Rilis `1.2.0 (4)`:** Diunggah manual ke Firebase App Distribution dengan release notes *"Beta 1.2.0+4 — Penambahan Firebase Crashlytics dan Analytics"*, status **Invited: 1, Accepted: 1** (`06-telemetry-release.png`), dan berhasil dibuka pada perangkat Android (`07-telemetry-installation.png`).

### B. Hasil Pengujian Manual di Perangkat Android
- **Autentikasi (`LoginPage`):** Login menggunakan mock authentication lokal (`AuthRepositoryImpl`) berhasil masuk ke halaman utama (`07a-beta-home.png`).
- **Pengumuman (`AnnouncementPage`):** Halaman pengumuman berhasil dibuka (`Pengumuman ID: 1`, `07b-beta-announcement.png`).
- **Debug FCM (`DebugPage`):** Token FCM, sumber event `getToken`, dan aksi subscribe/unsubscribe topik `pengumuman-kampus` berjalan (`07c-beta-debug-fcm.png`).
- **Asisten AI (`ChatScreen`):** Halaman Asisten AI Kampus terbuka dengan banner pengingat API Key dan riwayat percakapan (`07d-beta-ai-chat.png`).
- **Temuan UI:** Pada layar sempit (`07d-beta-ai-chat.png`), judul AppBar *"Asisten AI Kampus"* tampak berdempetan/sedikit tumpang tindih dengan ikon kunci pada `actions`.

---

## 4. Konfigurasi Telemetry (Crashlytics & Analytics)

Konfigurasi telah diimplementasikan pada commit `aee8656`:
- **Dependensi (`pubspec.yaml`):** `firebase_crashlytics: ^5.4.1` dan `firebase_analytics: ^12.6.1`.
- **Android Gradle:** Plugin `com.google.firebase.crashlytics` versi `3.0.3` ditambahkan pada `android/settings.gradle.kts` dan `android/app/build.gradle.kts`.
- **Global Error Handler (`lib/main.dart`):**
  - `FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;`
  - `PlatformDispatcher.instance.onError` meneruskan error asinkron ke `FirebaseCrashlytics.instance.recordError(error, stack, fatal: true)` dan mengembalikan `true` agar tidak terjadi pelaporan ganda.
- **Event Analytics Non-Sensitif (`lib/core/telemetry_service.dart`, `lib/pages/home_page.dart`):**
  - Event **`beta_feature_opened`** dengan parameter non-PII `screen_name` dan `feature_name` (`announcement`, `debug_fcm`, `notes`, `ai_chat`), dilindungi guard `Firebase.apps.isNotEmpty`.
  - Tidak ada email, password, token, atau isi catatan yang dikirim ke Firebase.
- **Kontrol Pengujian (`lib/pages/debug_page.dart`):**
  - Tombol **Uji Event Analytics** dan **Uji Non-Fatal Error Crashlytics** (`fatal: false`).

### Status Verifikasi Dashboard Firebase Console
- **Status Saat Ini:** **Belum terverifikasi di Firebase Console.**
- **Kendala Aktual:** Saat hendak mengaktifkan Analytics Debug Mode melalui ADB (`adb shell setprop debug.firebase.analytics.app com.example.campus_notify`), perangkat Android tidak terdeteksi oleh `adb devices` (`adb.exe: no devices/emulators found`), sehingga belum ada bukti screenshot penerimaan event di **Analytics DebugView** maupun laporan non-fatal di **Crashlytics Dashboard**.

---

## 5. Evaluasi & Keputusan Rilis

- **Keputusan:** **Tahan perluasan distribusi (*Hold for wider release*)** — pertahankan aplikasi hanya pada track pengujian privat terbatas.
- **Alasan Berbasis Bukti:**
  1. Distribusi beta via Firebase App Distribution dan fungsi inti aplikasi di perangkat memang berjalan (`1.2.0+3` dan `1.2.0+4`).
  2. Namun, sinyal monitoring (**Firebase Crashlytics** dan **Analytics DebugView**) **belum terverifikasi** masuk ke Firebase Console sehingga visibilitas crash/error pasca-rilis belum terbukti.
  3. Masih terdapat temuan minor UI pada `ChatScreen` (`07d-beta-ai-chat.png`) serta konfigurasi build masih memakai **debug signing** dan **`com.example.campus_notify`** yang tidak memenuhi syarat rilis publik Google Play.
- **Langkah Tindak Lanjut:**
  1. Hubungkan perangkat uji via ADB untuk memverifikasi `beta_feature_opened` di DebugView dan non-fatal error di Crashlytics.
  2. Perbaiki layout judul AppBar di `ChatScreen` agar responsif pada layar sempit.
  3. Siapkan `applicationId` unik dan keystore produksi (via `android/key.properties` yang sudah masuk `.gitignore`) sebelum rilis ke Play Console.

---

## 6. Penggunaan AI & Refleksi

### A. Penggunaan AI yang Bertanggung Jawab
- AI membantu menyusun rencana bertahap, konfigurasi Crashlytics/Analytics, serta penulisan dokumentasi tanpa memasukkan kredensial, token, email pribadi tester yang tidak relevan, atau API key ke dalam source code maupun prompt log.
- Seluruh saran AI diverifikasi secara nyata dengan `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos`, `flutter test`, build AAB/APK, dan instalasi langsung di perangkat Android.

### B. Refleksi
1. **Bukti apa yang diperlukan sebelum memperluas distribusi beta?**
   Bukti bahwa kandidat rilis lolos pemeriksaan statis & unit/widget test, berhasil diinstal dan dijalankan pada perangkat uji tanpa crash pada alur utama, serta bukti telemetry (Crashlytics & Analytics) benar-benar tercatat di dashboard monitoring.
2. **Bagaimana Anda memutuskan untuk menahan atau melanjutkan rilis?**
   Keputusan diambil berdasarkan bukti objektif: selama sinyal Crashlytics & Analytics belum terverifikasi di dashboard dan masih ada keterbatasan signing/UI minor, distribusi ditahan di lingkup privat terbatas dan tidak diperluas.
3. **Data apa yang tidak perlu dikirim ke layanan monitoring?**
   Email, password, token autentikasi/FCM, API key, isi catatan pribadi pengguna, dan data sensitif (PII) lainnya tidak boleh dikirim ke Firebase Analytics maupun Crashlytics.
