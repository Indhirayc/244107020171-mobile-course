# Security Review — Campus Notify (Week 15)

Dokumen ini berisi hasil pemeriksaan keamanan (*security review*) aktual pada proyek `15-week-15-secure-mobile-development/` sebelum perubahan *hardening* diterapkan, beserta pemetaan **OWASP Mobile Top 10 (2024)**.

---

## 1. Pemeriksaan Keamanan per Area

| Area yang Diperiksa | Kondisi Aktual Berdasarkan Kode | Temuan Keamanan | Risiko / Dampak | Rekomendasi Perbaikan | Status |
|---|---|---|---|---|---|
| **Secure Storage (`TokenStore`)** | `lib/features/auth/data/datasources/token_store.dart` dan `lib/data/token_store.dart` memakai `FlutterSecureStorage`, namun `clear()` memanggil `_storage.deleteAll()`. | `deleteAll()` menghapus seluruh isi `FlutterSecureStorage`, termasuk `ai_api_key` milik `AiService`. | Pengguna kehilangan Gemini API Key setiap kali logout. | Ubah `clear()` agar hanya menghapus `_accessKey` dan `_refreshKey` secara spesifik. | **Perlu Perbaikan** |
| **Autentikasi (`AuthRepositoryImpl`)** | `lib/features/auth/data/repositories/auth_repository_impl.dart` melakukan mock auth lokal (`email.contains('@')` & `password.length >= 6`). | Tidak ada verifikasi kredensial server maupun token JWT nyata. | Tidak layak digunakan sebagai autentikasi produksi. | Integrasikan backend auth nyata (Firebase Auth / OAuth2) saat backend tersedia; dokumentasikan keterbatasan simulasi. | **Perlu Perbaikan (Butuh Backend)** |
| **Secrets & API Key (`AiService`)** | `lib/ai/ai_service.dart` menyimpan Gemini API key di `FlutterSecureStorage`, namun mengirimkannya via query URL `?key=$apiKey` (baris 81). Tidak ada `.env` atau secret hardcode. | API key di query parameter URL rentan tercatat pada log HTTP/proxy/server atau stack trace. | Kebocoran API key pengguna jika URL tercatat. *(Memindahkan ke header mengurangi eksposur URL, namun key di sisi klien tetap bukan rahasia absolut bila perangkat dikompromikan).* | Pindahkan pengiriman ke header `x-goog-api-key` dan pastikan error handling tidak mencetak API key. | **Perlu Perbaikan** |
| **Komunikasi API (`Dio` & `http`)** | `lib/data/api_client.dart` memakai `baseUrl: 'https://example-campus-api.test'` (placeholder). `AiService` memakai HTTPS. | Belum ada `network_security_config.xml` maupun `android:usesCleartextTraffic="false"` di Android; belum ada certificate pinning karena belum ada server produksi. | Risiko cleartext traffic tidak disengaja di Android jika ada URL HTTP di masa depan. | Tambahkan `android:usesCleartextTraffic="false"` dan `network_security_config.xml`. Certificate pinning tidak diterapkan karena tidak ada server produksi untuk diuji. | **Perlu Perbaikan** *(Pinning: Tidak Relevan Saat Ini)* |
| **Privacy & Logging** | `lib/main.dart` (5x) dan `lib/messaging/push_service.dart` (14x) memanggil `debugPrint`. Token FCM sudah dipotong 12 karakter (`_shortenToken`). `TelemetryService` hanya mengirim parameter non-PII. | `debugPrint` belum dibatasi dengan `kDebugMode`, sehingga tetap aktif di build release/profile. | Informasi operasional/routing dan potongan token dapat muncul di logcat perangkat. | Buat helper logging aman yang hanya mencetak saat `kDebugMode == true`. | **Perlu Perbaikan** |
| **AndroidManifest Hardening** | `android/app/src/main/AndroidManifest.xml` hanya meminta `POST_NOTIFICATIONS` dan mengekspor `MainActivity` (launcher). | `android:allowBackup` dan `android:usesCleartextTraffic` belum disetel `false`; belum ada `networkSecurityConfig`. | Data aplikasi berpotensi ikut ter-backup oleh sistem Android secara default. | Set `android:allowBackup="false"`, `android:usesCleartextTraffic="false"`, dan `android:networkSecurityConfig="@xml/network_security_config"`. | **Perlu Perbaikan** |
| **Build Release & Signing** | `android/app/build.gradle.kts` memakai `signingConfigs.getByName("debug")` untuk `release`, dan belum mengaktifkan `isMinifyEnabled`. | Debug signing dan belum adanya R8/obfuscation pada build release. | APK/AAB lebih mudah di-reverse engineer dan tidak memenuhi syarat rilis Play Store. | Aktifkan `isMinifyEnabled = true` & `isShrinkResources = true` (verifikasi kompatibilitas build); gunakan keystore produksi terpisah saat rilis nyata. | **Perlu Perbaikan** |
| **Konfigurasi iOS (`Info.plist`)** | `ios/Runner/Info.plist` tidak mendefinisikan `NSAllowsArbitraryLoads`. | App Transport Security (ATS) HTTPS aktif secara default. | Tidak ditemukan kelonggaran cleartext pada iOS. | Pertahankan konfigurasi ATS default. | **Aman** |
| **Validasi Input & Deep Link** | `isValidNoteTitle`, validasi input kosong di `AiService.ask`, dan `routeFromPath` di `lib/core/format.dart`. | Validasi dasar input dan sanitasi route notifikasi sudah berjalan dan teruji unit test. | Mencegah input kosong dan navigasi route tidak sah. | Pertahankan dan lengkapi unit test keamanan. | **Aman** |
| **Dependensi (`pubspec.lock`)** | `flutter pub outdated` menunjukkan beberapa paket minor/major di bawah versi terbaru (`firebase_core` `4.15.2`, `go_router` `18.0.2`, `http` `1.6.0`). | Dependensi terkunci di `pubspec.lock`, namun ada versi lebih baru di pub.dev. | Potensi tertinggal perbaikan bug/keamanan minor pada versi lebih baru. | Catat status dependensi di risk register; upgrade dilakukan terencana agar tidak memutus kompatibilitas Firebase/Gradle. | **Perlu Perbaikan (Terencana)** |

---

## 2. Pemetaan OWASP Mobile Top 10 (2024)

| Kategori | Status | Bukti / Dasar Aktual pada Kode |
|---|---|---|
| **M1: Improper Credential Usage** | **Ada temuan** | `lib/ai/ai_service.dart:81` mengirim Gemini API key via query URL `?key=$apiKey`; `buildTypes.release` memakai debug signing. |
| **M2: Inadequate Supply Chain Security** | **Sudah memiliki kontrol** | Versi dikunci pada `pubspec.lock`; pipeline CI memeriksa `flutter pub get`, `analyze`, dan `test`. |
| **M3: Insecure Authentication/Authorization** | **Ada temuan** | `lib/features/auth/data/repositories/auth_repository_impl.dart` masih mock authentication lokal tanpa server/JWT nyata. |
| **M4: Insufficient Input/Output Validation** | **Sudah memiliki kontrol** | `isValidNoteTitle`, validasi input `AiService.ask`, dan allowlist `routeFromPath`. |
| **M5: Insecure Communication** | **Ada temuan** | Belum ada `network_security_config.xml` dan `android:usesCleartextTraffic="false"` di `AndroidManifest.xml`; endpoint `Dio` masih placeholder. |
| **M6: Inadequate Privacy Controls** | **Ada temuan** | 19 `debugPrint` tanpa guard `kDebugMode`; `TokenStore.clear()` memakai `deleteAll()`; `android:allowBackup` belum `false`. |
| **M7: Insufficient Binary Protections** | **Ada temuan** | `android/app/build.gradle.kts` belum mengaktifkan `isMinifyEnabled = true` (R8) dan masih memakai debug signing. |
| **M8: Security Misconfiguration** | **Ada temuan** | `AndroidManifest.xml` belum menyetel `android:allowBackup="false"` dan `android:usesCleartextTraffic="false"`. |
| **M9: Insecure Data Storage** | **Sudah memiliki kontrol** | `TokenStore` dan `AiService` menggunakan `FlutterSecureStorage` (catatan: SQLite `campus_notes.db` lokal belum terenkripsi). |
| **M10: Insufficient Cryptography** | **Tidak relevan dengan arsitektur saat ini** | Aplikasi tidak mengimplementasikan kriptografi kustom; enkripsi penyimpanan rahasia diserahkan ke `FlutterSecureStorage` (OS Keystore). |
