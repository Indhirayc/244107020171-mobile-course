# 15-week-15-secure-mobile-development: Secure Mobile Development

**Mata Kuliah:** Pemrograman Mobile  
**Jurusan / Program Studi:** Teknologi Informasi / D-IV Teknik Informatika  
**Politeknik Negeri Malang**

---

## 🎯 1. Identitas & Tujuan Praktikum

Praktikum Minggu 15 menerapkan prinsip **Secure Mobile Development** pada aplikasi **Campus Notify** (`campus_notify`), mencakup audit keamanan aplikasi Flutter yang sudah ada, *threat modeling*, pemetaan **OWASP Mobile Top 10 (2024)**, implementasi *hardening* pada kode serta konfigurasi Android/R8, hingga verifikasi dan dokumentasi keterbatasan secara objektif.

---

## 📚 2. Tujuan Pembelajaran

1. Melakukan audit keamanan menyeluruh pada aplikasi Flutter (penyimpanan kredensial, komunikasi jaringan, logging, konfigurasi Android/iOS, dan dependensi);
2. Menyusun *threat modeling* (aset, aktor, *trust boundary*, analisis STRIDE) dan *risk register*;
3. Memetakan kondisi aktual aplikasi terhadap **OWASP Mobile Top 10 (2024)**;
4. Menerapkan *hardening* yang realistis pada kode Dart, `AndroidManifest.xml`, `network_security_config.xml`, serta release build R8;
5. Memverifikasi hasil *hardening* dengan unit test, static analysis, dan build APK, serta melaporkan status pengujian dan keterbatasan secara jujur.

---

## 🛡️ 3. Ringkasan Materi & Lingkup Pengerjaan

Pengerjaan pada proyek `15-week-15-secure-mobile-development/` meliputi:
1. **Tahap 1 — Persiapan Proyek:** Penyalinan basis proyek dari Week 14 tanpa mengubah proyek Week 14, penyiapan kerangka `docs/` (`threat-model.md`, `security-review.md`, `risk-register.md`), dan verifikasi baseline.
2. **Tahap 2 — Threat Modeling & Security Review:** Pemetaan 5 aset utama (`A-01` s.d. `A-05`), analisis STRIDE, pemeriksaan 10 area keamanan, pemetaan OWASP Mobile Top 10 (2024), dan penyusunan daftar risiko `R-01` s.d. `R-07`.
3. **Tahap 3 — Implementasi Hardening:**
   - **3A (Kode Aplikasi):** Pemindahan Gemini API key dari query URL ke header `x-goog-api-key` (`lib/ai/ai_service.dart`), isolasi `TokenStore.clear()` agar tidak menghapus `ai_api_key` (`lib/features/auth/data/datasources/token_store.dart`), pembatasan `debugPrint` melalui `logDebug()` (`lib/core/debug_log.dart`) dengan `kDebugMode`, serta unit test tambahan (`test/chat_ai_test.dart`, `test/token_store_test.dart`).
   - **3B (Android Security Configuration):** Penambahan `android:allowBackup="false"`, `android:usesCleartextTraffic="false"`, dan `android:networkSecurityConfig="@xml/network_security_config"` pada `AndroidManifest.xml` serta pembuatan `android/app/src/main/res/xml/network_security_config.xml` (`cleartextTrafficPermitted="false"`).
   - **3C (Release Build Hardening):** Pengaktifan `isMinifyEnabled = true` dan `isShrinkResources = true` (R8) pada `buildTypes.release` di `android/app/build.gradle.kts`, menghasilkan `app-release.apk` berukuran **51.8 MB** (`54,276,273` bytes).

---

## 🔍 4. Ringkasan Threat Modeling, Security Review, & OWASP Mobile Top 10 (2024)

- **Threat Model lengkap:** [docs/threat-model.md](docs/threat-model.md)
- **Security Review & OWASP 2024 lengkap:** [docs/security-review.md](docs/security-review.md)
- **Risk Register lengkap:** [docs/risk-register.md](docs/risk-register.md)

Ringkasan status utama pasca-hardening:
- **FIXED:** Isolasi `TokenStore.clear()` (`token_store_test.dart`), pembatasan logging `kDebugMode` (`logDebug`), konfigurasi `AndroidManifest.xml` & `network_security_config.xml` (`XML_VALID`).
- **PARTIALLY MITIGATED:** Pengiriman Gemini API key via header `x-goog-api-key` (masih di sisi klien bila perangkat dikompromikan), komunikasi HTTPS tanpa certificate pinning (belum ada server produksi), dan R8 minification (aktif & build sukses, namun masih debug signing dan belum diuji runtime di perangkat).
- **OPEN (Butuh Backend):** `AuthRepositoryImpl` masih menggunakan mock authentication lokal dan `api_client.dart` masih memakai placeholder `example-campus-api.test`.

---

## 🧪 5. Hasil Pengujian & Verifikasi Akhir

| Pengujian | Status | Keterangan |
|---|---|---|
| `flutter pub get` | **PASS** | Dependencies berhasil diperoleh |
| `flutter analyze --fatal-infos` | **PASS** | No issues found |
| `flutter test` | **PASS** | 35/35 test lulus |
| XML validation | **PASS** | `AndroidManifest.xml` dan `network_security_config.xml` valid |
| `flutter build apk --debug` | **PASS** | Debug APK berhasil dibuat |
| `flutter build apk --release` | **PASS** | Release APK dengan R8 berhasil dibuat (**51.8 MB** / `54,276,273` bytes) |
| Instalasi release APK | **NOT TESTED** | Tidak ada perangkat pada `adb devices` |
| Runtime startup | **NOT TESTED** | Belum diuji di perangkat |
| Mock authentication runtime | **NOT TESTED** | Belum diuji di perangkat |
| Token storage runtime | **NOT TESTED** | Unit test tersedia (`token_store_test.dart`), runtime belum diuji |
| Fitur Catatan dan Pengumuman runtime | **NOT TESTED** | Belum diuji di perangkat |
| AI runtime | **NOT TESTED** | Unit test tersedia (`chat_ai_test.dart`), runtime belum diuji |
| Firebase/FCM runtime | **NOT TESTED** | Belum diuji di perangkat |

---

## ⚠️ 6. Keterbatasan Implementasi

1. Release signing masih menggunakan **debug signing** (`signingConfigs.getByName("debug")`).
2. Belum ada pengujian runtime APK release pada perangkat fisik (`adb devices` tidak mendeteksi perangkat).
3. Mock authentication belum menggunakan backend autentikasi nyata.
4. API backend masih menggunakan placeholder `example-campus-api.test`.
5. Gemini API Key tetap dapat diekstrak dari aplikasi klien jika perangkat dikompromikan.
6. Certificate pinning belum diterapkan karena belum tersedia backend produksi yang dapat diverifikasi.
7. Keberhasilan build R8 belum membuktikan semua fungsi berjalan normal saat runtime.

---

## 📸 7. Dokumentasi Tangkapan Layar

- Struktur Proyek Week 15: [01-project-structure.png](screenshots/01-project-structure.png)

*(Skenario runtime perangkat fisik belum diuji sehingga tidak ada screenshot runtime yang dibuat atau disimulasikan).*

---

## 💡 8. Refleksi Pembelajaran

1. **Mengapa keamanan aplikasi mobile tidak cukup hanya mengandalkan sisi klien?**
   Aplikasi klien berjalan di perangkat yang dikuasai pengguna/penyerang; memindahkan API key ke HTTP header atau mengaktifkan R8 hanya mengurangi risiko permukaan (seperti kebocoran di URL log atau kemudahan *reverse engineering*), tetapi autentikasi nyata dan perlindungan secret absolut tetap membutuhkan backend server.
2. **Apa pentingnya memisahkan lingkup `FIXED`, `PARTIALLY MITIGATED`, dan `NOT TESTED`?**
   Pelaporan yang jujur mencegah rasa aman palsu (*false sense of security*): keberhasilan `flutter build apk --release` dengan R8 dan lulusnya 35 unit test membuktikan integritas kode dan konfigurasi build, tetapi tetap membutuhkan pengujian runtime di perangkat sebelum rilis ke pengguna.

---

## 🔗 9. Referensi

- [Week 15: Secure Mobile Development (Polinema Flutter Codelab)](https://jti-polinema.github.io/flutter-codelab/15-minggu-15-secure-mobile-development/index.html)
- [OWASP Mobile Top 10 (2024)](https://owasp.org/www-project-mobile-top-10/)
- [Android Network Security Configuration](https://developer.android.com/privacy-and-security/security-config)
- [Flutter: Obfuscating Dart code & Shrink/R8](https://docs.flutter.dev/deployment/obfuscate)
