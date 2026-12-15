# Security Review — Campus Notify (Week 15 — Post-Hardening)

Dokumen ini mencatat hasil pemeriksaan keamanan (*security review*) beserta status terbaru setelah implementasi *hardening* **Tahap 3A–3C** pada `15-week-15-secure-mobile-development/`.

---

## 1. Status Temuan Keamanan per Area

| Area yang Diperiksa | Bukti Implementasi / Kondisi Terkini | Risiko yang Tersisa | Status |
|---|---|---|---|
| **Pengiriman Gemini API Key (`AiService`)** | `lib/ai/ai_service.dart` memindahkan API key dari query URL `?key=...` ke header `'x-goog-api-key'`. Diverifikasi oleh `test/chat_ai_test.dart`. | API key di sisi klien tetap dapat diekstrak bila perangkat dikompromikan; bukan rahasia absolut tanpa backend proxy. | **PARTIALLY MITIGATED** |
| **Isolasi `TokenStore.clear()`** | `lib/features/auth/data/datasources/token_store.dart` menghapus hanya `_accessKey` dan `_refreshKey` (bukan `deleteAll()`). Diverifikasi oleh `test/token_store_test.dart`. | Tidak menghapus `ai_api_key` saat logout. | **FIXED** |
| **Pembatasan Logging (`kDebugMode`)** | `lib/core/debug_log.dart` (`logDebug`) membatasi 19 pemanggilan log di `lib/main.dart` dan `lib/messaging/push_service.dart` hanya pada `kDebugMode == true`. | Pengamatan logcat langsung pada perangkat fisik untuk APK release belum dijalankan. | **FIXED** *(Statis/Kode)* |
| **AndroidManifest & Network Security** | `AndroidManifest.xml` menyetel `android:allowBackup="false"`, `android:usesCleartextTraffic="false"`, dan `android:networkSecurityConfig="@xml/network_security_config"` (`cleartextTrafficPermitted="false"`). XML valid & debug build sukses. | Perlu verifikasi runtime pada perangkat fisik. | **FIXED** *(Konfigurasi)* |
| **R8 Minification & Resource Shrinking** | `android/app/build.gradle.kts` (`buildTypes.release`) mengaktifkan `isMinifyEnabled = true` dan `isShrinkResources = true`. `flutter build apk --release` berhasil (**51.8 MB** / `54,276,273` bytes). | Keberhasilan build R8 belum membuktikan seluruh fitur berjalan normal saat runtime; release masih memakai **debug signing**. | **PARTIALLY MITIGATED** |
| **Autentikasi (`AuthRepositoryImpl`)** | Masih berupa **mock authentication** lokal (`email.contains('@')` & `password.length >= 6`). | Tidak ada verifikasi server, tidak layak untuk produksi. | **OPEN** *(Butuh Backend)* |
| **API Backend & Certificate Pinning** | `lib/data/api_client.dart` masih memakai placeholder `https://example-campus-api.test`. | Tidak ada server produksi yang dapat diverifikasi untuk certificate pinning. | **NOT APPLICABLE** *(Saat Ini)* |
| **Konfigurasi iOS (`Info.plist`)** | `ios/Runner/Info.plist` tidak mendefinisikan `NSAllowsArbitraryLoads` (ATS HTTPS aktif default). | Tidak ditemukan kelonggaran cleartext. | **FIXED / AMAN** |
| **Validasi Input & Deep Link** | `isValidNoteTitle`, `AiService.ask` check, dan `routeFromPath` allowlist. | Terkendali dan teruji unit test. | **FIXED / AMAN** |

---

## 2. Pemetaan OWASP Mobile Top 10 (2024) — Kondisi Akhir

| Kategori OWASP (2024) | Status Akhir | Keterangan & Bukti Aktual |
|---|---|---|
| **M1: Improper Credential Usage** | **PARTIALLY MITIGATED** | API key dipindahkan ke header `x-goog-api-key` (`chat_ai_test.dart` lulus), namun key sisi klien tetap dapat diekstrak pada perangkat yang dikompromikan dan release build masih memakai debug signing. |
| **M2: Inadequate Supply Chain Security** | **FIXED / TERKENDALI** | Versi dependensi terkunci di `pubspec.lock`, diperiksa via `flutter analyze --fatal-infos` dan `flutter test`. |
| **M3: Insecure Authentication/Authorization** | **OPEN** | `AuthRepositoryImpl` masih menggunakan mock authentication lokal tanpa verifikasi backend nyata. |
| **M4: Insufficient Input/Output Validation** | **FIXED / TERKENDALI** | Validasi judul catatan, input kosong AI, dan sanitasi deep-link `routeFromPath` berjalan dan teruji. |
| **M5: Insecure Communication** | **PARTIALLY MITIGATED** | `usesCleartextTraffic="false"` dan `network_security_config.xml` aktif; certificate pinning tidak diterapkan karena belum ada backend produksi. |
| **M6: Inadequate Privacy Controls** | **FIXED** *(Kode & Manifest)* | `logDebug` dibatasi `kDebugMode`, `TokenStore.clear()` terisolasi, `allowBackup="false"` diterapkan. |
| **M7: Insufficient Binary Protections** | **PARTIALLY MITIGATED** | R8 (`isMinifyEnabled = true`, `isShrinkResources = true`) aktif dan build sukses, namun release signing masih debug signing dan runtime belum diuji di perangkat. |
| **M8: Security Misconfiguration** | **FIXED** *(Konfigurasi)* | `AndroidManifest.xml` dan `network_security_config.xml` sudah dikonfigurasi secara eksplisit dan tervalidasi XML. |
| **M9: Insecure Data Storage** | **PARTIALLY MITIGATED** | Token & API key disimpan di `FlutterSecureStorage` dengan isolasi logout (`token_store_test.dart` lulus); SQLite `campus_notes.db` lokal tidak terenkripsi. |
| **M10: Insufficient Cryptography** | **NOT APPLICABLE** | Tidak ada kriptografi kustom; enkripsi kredensial mengandalkan `FlutterSecureStorage` (OS Keystore). |
