# 14-week-14-deployment-monitoring: Deployment & Monitoring

**Mata Kuliah:** Pemrograman Mobile  
**Jurusan / Program Studi:** Teknologi Informasi / D-IV Teknik Informatika  
**Politeknik Negeri Malang**

---

## 🎯 Deskripsi & Tujuan Praktikum

Praktikum Minggu 14 berfokus pada proses **Deployment & Monitoring** aplikasi **Campus Notify** (`campus_notify`), mulai dari penyiapan kandidat rilis (*release candidate*), build **Android App Bundle (AAB)** dan **APK**, distribusi beta privat melalui **Firebase App Distribution**, integrasi **Firebase Crashlytics** dan **Firebase Analytics**, hingga evaluasi keputusan rilis berbasis bukti.

---

## 🏛️ Arsitektur Deployment & Monitoring

```mermaid
flowchart LR
    Code["Kandidat Rilis\n(1.2.0+3 & 1.2.0+4)"] --> Checks["Format, Analyze,\n& 34 Unit/Widget Tests"]
    Checks --> Build["Build AAB & APK\n(Release)"]
    Build --> Dist["Firebase App Distribution\n(campus-notify-7f567)"]
    Dist --> Device["Perangkat Android Uji\n(Instalasi & Uji Fitur)"]
    Device --> Telemetry["Crashlytics & Analytics\n(Belum Terverifikasi di Console)"]
    Telemetry --> Decision["Evaluasi & Keputusan Rilis\n(Hold / Tahan Perluasan)"]
```

---

## 🛠️ Hasil Pengerjaan & Status Pengujian

### 1. Kandidat Rilis & Pemeriksaan Kualitas
- **Versi kandidat beta awal:** `1.2.0+3` (commit `3049cbb`), menghasilkan `app-release.aab` (**50.1 MB**) dan `app-release.apk` (**51.1 MB**).
- **Versi kandidat telemetry:** `1.2.0+4` (commit `d4ddd90`), menghasilkan `app-release.apk` (**51.8 MB**).
- **Signing:** Masih menggunakan debug signing (`signingConfigs.getByName("debug")`) untuk pengujian internal privat; aturan `.gitignore` telah diperbarui agar `*.jks`, `*.keystore`, dan `android/key.properties` tidak pernah ter-commit.
- **Pemeriksaan kualitas:**
  - `dart format --output=none --set-exit-if-changed .` → **Lulus** (`0` perubahan).
  - `flutter analyze --fatal-infos` → **Lulus** (`No issues found!`).
  - `flutter test` → **Lulus** (**34/34** unit & widget test berhasil).

### 2. Distribusi Beta & Pengujian Perangkat
- Karena akses **Google Play Console** tidak tersedia, distribusi dilakukan melalui **Firebase App Distribution** (project `campus-notify-7f567`, package `com.example.campus_notify`).
- Build `1.2.0 (3)` dan `1.2.0 (4)` (`Invited: 1`, `Accepted: 1`) berhasil dipasang dan dijalankan pada perangkat Android.
- Pengujian manual di perangkat memverifikasi alur Login (mock auth), Home, Pengumuman, Debug FCM, dan Asisten AI Kampus (ditemukan catatan minor UI judul AppBar Asisten AI agak berdempetan dengan ikon kunci di layar sempit).

### 3. Integrasi & Status Verifikasi Telemetry
- **Crashlytics:** `firebase_crashlytics: ^5.4.1`, plugin Gradle `com.google.firebase.crashlytics:3.0.3`, serta `FlutterError.onError` dan `PlatformDispatcher.instance.onError` pada `lib/main.dart`.
- **Analytics:** `firebase_analytics: ^12.6.1`, helper `TelemetryService` (`lib/core/telemetry_service.dart`) mencatat event non-sensitif `beta_feature_opened` (`screen_name`, `feature_name`) serta tombol uji aman di `DebugPage`.
- **Status verifikasi Firebase Console:** **Belum terverifikasi** — perangkat Android tidak terdeteksi oleh `adb devices` saat hendak mengaktifkan Analytics Debug Mode, sehingga belum ada bukti penerimaan event/error di dashboard Firebase Console.

Laporan lengkap evaluasi dan keputusan rilis tersedia di [docs/release-report.md](docs/release-report.md).

---

## 📸 Dokumentasi Tangkapan Layar (Screenshots)

### Tahap 1–2: Struktur Proyek, Versi, Pemeriksaan Kualitas, & Build AAB
- Struktur Proyek Week 14: [01-project-structure.png](screenshots/01-project-structure.png)
- Versi `1.2.0+3` di `pubspec.yaml`: [02-release-version.png](screenshots/02-release-version.png)
- Hasil `flutter analyze --fatal-infos`: [03-flutter-analyze.png](screenshots/03-flutter-analyze.png)
- Hasil `flutter test`: [04-flutter-test.png](screenshots/04-flutter-test.png)
- Hasil Build `app-release.aab`: [05-aab-build.png](screenshots/05-aab-build.png)

### Tahap 3: Distribusi Beta via Firebase App Distribution & Instalasi
- Upload & Rilis `1.2.0 (3)`: [06a-app-distribution-upload.png](screenshots/06a-app-distribution-upload.png), [06b-app-distribution-testers.png](screenshots/06b-app-distribution-testers.png), [06c-app-distribution-release-notes.png](screenshots/06c-app-distribution-release-notes.png), [06-internal-distribution.png](screenshots/06-internal-distribution.png)
- Email Undangan Tester: [06d-tester-invitation-email.png](screenshots/06d-tester-invitation-email.png)
- Instalasi & Pengujian Fitur `1.2.0 (3)` di Perangkat: [07-beta-installation.png](screenshots/07-beta-installation.png), [07a-beta-home.png](screenshots/07a-beta-home.png), [07b-beta-announcement.png](screenshots/07b-beta-announcement.png), [07c-beta-debug-fcm.png](screenshots/07c-beta-debug-fcm.png), [07d-beta-ai-chat.png](screenshots/07d-beta-ai-chat.png)
- Distribusi & Instalasi Rilis Telemetry `1.2.0 (4)`: [06-telemetry-release.png](screenshots/06-telemetry-release.png), [07-telemetry-installation.png](screenshots/07-telemetry-installation.png)

---

## 📄 Salinan Utuh Jobsheet Asli Week 14

1. Selamat datang
Terakhir diperbarui: 22 November 2026
[Bahasa Indonesia](https://jti-polinema.github.io/flutter-codelab/14-minggu-14-deployment-monitoring/index.html) | [English](https://jti-polinema.github.io/flutter-codelab/14-minggu-14-deployment-monitoring/index-en.html)
Pada minggu sebelumnya, Anda mengotomatiskan pemeriksaan dan menghasilkan artefak aplikasi. Sekarang, Anda akan menyiapkan rilis beta terbatas, mengumpulkan umpan balik, dan memantau crash serta penggunaan fitur setelah rilis.
Tujuan pembelajaran
menjelaskan alur kandidat rilis hingga pengujian beta;
menyiapkan versi aplikasi dan Android App Bundle (AAB) untuk pengujian internal;
mengonfigurasi Firebase Crashlytics dan Analytics untuk pengujian;
meninjau sinyal rilis dan menentukan tindak lanjut berdasarkan bukti;
menggunakan AI secara bertanggung jawab saat menganalisis log.
Persiapan
Project Flutter yang sudah dapat dibangun dan memiliki test yang lulus.
Repository Git dan akses ke pipeline CI dari minggu sebelumnya.
Project Firebase untuk Android; siapkan akses Google Play Console jika tersedia.
Perangkat Android untuk menguji build beta. Jangan memakai data produksi.
Catatan: Distribusi internal tetap merupakan rilis aplikasi. Gunakan tester yang diundang, lindungi signing key, dan jangan memasukkan data pribadi/rahasia ke log.
2. Memahami alur rilis dan monitoring
1. Dari CI ke rilis beta
Pipeline CI pada minggu sebelumnya menghasilkan build yang telah diperiksa. Untuk mengujinya dengan pengguna terbatas, buat kandidat rilis yang dapat ditelusuri, distribusikan melalui track pengujian, lalu amati hasil penggunaan.
Pastikan commit kandidat lulus analisis dan test.
Naikkan nomor build, lalu buat AAB release.
Unggah AAB ke track pengujian internal dan undang tester.
Kumpulkan laporan, crash, dan sinyal penggunaan yang relevan.
Reproduksi masalah, perbaiki, dan tentukan apakah rilis dilanjutkan.
2. Track pengujian
Google Play menyediakan track pengujian dengan audiens dan proses yang berbeda. Internal testing sesuai untuk pemeriksaan awal oleh kelompok kecil. Persyaratan akun dan proses Play Console dapat berubah; ikuti petunjuk terbaru di console.
Jika akun Play Console tidak tersedia, gunakan Firebase App Distribution untuk mendistribusikan build uji secara privat. Dokumentasikan layanan dan keterbatasan yang digunakan.
3. Menyiapkan kandidat rilis
1. Catat versi dan commit
Di pubspec.yaml, versi seperti 1.0.0+21 menyatakan versi aplikasi 1.0.0 dan build number 21. Naikkan build number untuk setiap unggahan baru. Kaitkan kandidat dengan commit atau tag Git dan tulis perubahan/batasan pada catatan rilis.
2. Jalankan pemeriksaan dan build
flutter pub get dart format --output=none --set-exit-if-changed . flutter analyze --fatal-infos flutter test flutter build appbundle --release
Pastikan analisis dan test lulus pada commit yang akan dirilis.
Periksa konfigurasi release dan signing sesuai dokumentasi Flutter.
AAB biasanya dibuat di build/app/outputs/bundle/release/.
Simpan AAB dengan catatan commit dan hasil CI; jangan bagikan secara publik.
Jangan menaruh keystore, password, atau token di repository maupun log. Jangan menganggap nilai yang dikompilasi ke aplikasi sebagai rahasia.
4. Mendistribusikan melalui pengujian internal
1. Play Console
Buat atau pilih aplikasi di Play Console, lalu buka track Internal testing.
Tambahkan tester melalui daftar email atau grup yang diizinkan.
Buat rilis, unggah AAB, isi catatan rilis, lalu tinjau peringatan yang ditampilkan.
Mulai distribusi internal dan bagikan tautan opt-in hanya kepada tester.
Minta tester menginstal aplikasi dan memeriksa alur utama pada perangkatnya.
2. Alternatif distribusi privat
Jika belum memiliki akses Play Console, gunakan Firebase App Distribution atau metode privat yang disetujui pengajar. Pastikan tester dan versi build tercatat. Jalur alternatif ini tetap perlu bukti instalasi dan pengujian.
3. Catat bukti
Untuk setiap laporan, tulis versi/build, jenis perangkat dan OS, langkah reproduksi, hasil yang diharapkan, hasil aktual, serta bukti yang sudah disamarkan. Jangan meminta tester mengirim kredensial atau data pribadi.
5. Mengumpulkan crash dan event Analytics
1. Siapkan Firebase
Ikuti panduan resmi FlutterFire untuk menghubungkan aplikasi ke Firebase. Tambahkan paket berikut dan selesaikan konfigurasi platform sebelum menginisialisasi Firebase:
flutter pub add firebase_crashlytics firebase_analytics flutterfire configure
Tambahkan penanganan error setelah Firebase.initializeApp() selesai, misalnya pada awal main():
Impor dart:ui untuk PlatformDispatcher, serta paket Firebase yang digunakan.
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError; PlatformDispatcher.instance.onError = (error, stack) { FirebaseCrashlytics.instance.recordError( error, stack, fatal: true, ); return true; };
Ikuti dokumentasi Firebase untuk impor, konfigurasi Gradle, dan langkah platform terbaru. Verifikasi bahwa error uji muncul dengan versi yang benar di dashboard Crashlytics.
2. Catat event yang tidak sensitif
await FirebaseAnalytics.instance.logEvent( name: 'beta_feedback_sent', parameters: {'screen_name': 'home'}, );
Catat aksi yang berguna untuk evaluasi, bukan isi formulir, email, token, atau pengenal pribadi. Dokumentasikan arti nama event dan parameter.
Uji crash fatal hanya pada build/perangkat uji. Hindari mengirim data pribadi ke Analytics, Crashlytics, maupun AI.
6. Menguji telemetry dan mengambil keputusan rilis
1. Verifikasi telemetry
Jalankan build uji dan picu event Analytics non-sensitif yang sudah direncanakan.
Kirim satu error non-fatal buatan untuk memastikan Crashlytics menerima laporan.
Untuk menguji crash fatal, ikuti instruksi uji resmi dan gunakan perangkat uji saja.
Tunggu pemrosesan, lalu periksa event, versi aplikasi, perangkat, serta stack trace.
Pastikan laporan tidak memuat kredensial atau data pribadi.
2. Pantau dan triage
Bandingkan crash-free users/sessions, issue baru, jumlah pengguna terdampak, versi, dan laporan tester. Data agregat adalah sinyal, bukan bukti tunggal akar masalah. Reproduksi bug dan cocokkan dengan stack trace sebelum menyimpulkan.
Jika masalah berdampak pada alur utama atau berisiko bagi pengguna, tahan perluasan distribusi dan ikuti prosedur penghentian/rollback track. Catat alasan, bukti, penanggung jawab, dan versi perbaikan.
3. AI dan log
Sebelum meminta AI menganalisis log, hapus token, email, ID pengguna, URL privat, dan payload sensitif. Minta hipotesis beserta bukti dan langkah reproduksi; verifikasi hasilnya menggunakan kode, test, serta perangkat.
7. Tugas, refleksi, dan referensi
Tugas
Siapkan kandidat beta dengan versi/build number, commit, AAB, dan hasil pemeriksaan yang tercatat.
Distribusikan ke Internal testing atau Firebase App Distribution dan uji pada perangkat.
Konfigurasikan Crashlytics serta satu event Analytics non-sensitif; verifikasi pada dashboard.
Buat docs/release-report.md yang berisi bukti distribusi, hasil uji, temuan, dampak, keputusan, dan langkah berikutnya.
Catat penggunaan AI, konteks log yang disamarkan, dan cara memverifikasi saran AI.
Jika akses layanan tidak tersedia, dokumentasikan demonstrasi alternatif dan keterbatasannya. Jangan membuat bukti dashboard atau distribusi yang tidak benar-benar dilakukan.
Refleksi
Bukti apa yang diperlukan sebelum memperluas distribusi beta?
Bagaimana Anda memutuskan untuk menahan atau melanjutkan rilis?
Data apa yang tidak perlu dikirim ke layanan monitoring?
Referensi pendukung
[Slide Minggu 14: Deployment dan Monitoring (Indonesia)](https://jti-polinema.github.io/flutter-codelab/00-slides/Week_14_Deployment_Monitoring.html)
[Flutter: Build and release an Android app](https://docs.flutter.dev/deployment/android)
[Google Play: Internal testing](https://support.google.com/googleplay/android-developer/answer/9845334)
[Firebase Crashlytics for Flutter](https://firebase.google.com/docs/crashlytics/flutter/get-started)
[Firebase Analytics for Flutter](https://firebase.google.com/docs/analytics/get-started?platform=flutter)
[Firebase App Distribution](https://firebase.google.com/docs/app-distribution)
