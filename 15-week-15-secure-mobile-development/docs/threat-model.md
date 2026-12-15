# Threat Model — Campus Notify (Week 15 — Post-Hardening)

Dokumen ini memodelkan ancaman (*threat modeling*) pada aplikasi **Campus Notify** (`15-week-15-secure-mobile-development/`) serta mencerminkan kondisi **setelah implementasi hardening Tahap 3A–3C**.

---

## 1. Aset yang Perlu Dilindungi

| ID Aset | Nama Aset | Lokasi Aktual di Kode | Sensitivitas |
|---|---|---|---|
| **A-01** | **Gemini API Key Pengguna (`ai_api_key`)** | `lib/ai/ai_service.dart` (`FlutterSecureStorage`) | Tinggi — kuota & akses API eksternal |
| **A-02** | **Sesi & Token Autentikasi (`access_token`, `refresh_token`)** | `lib/features/auth/data/datasources/token_store.dart` | Sedang–Tinggi *(saat ini masih token simulasi mock auth)* |
| **A-03** | **Database Catatan Lokal (`campus_notes.db`)** | `lib/features/notes/data/datasources/notes_database.dart` (`sqflite`) | Sedang — data catatan pengguna |
| **A-04** | **Konfigurasi & Token FCM + Deep Link Route** | `lib/messaging/push_service.dart`, `lib/routes.dart`, `lib/pages/debug_page.dart` | Rendah–Sedang |
| **A-05** | **Binary Aplikasi & Konfigurasi Release Android** | `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`, `network_security_config.xml` | Sedang–Tinggi |

---

## 2. Aktor & Sumber Ancaman

1. **Pengguna / Penyerang Lokal dengan Akses Fisik atau ADB:** Mencoba mengekstrak backup aplikasi, membaca logcat sistem, atau melakukan *reverse engineering* APK.
2. **Penyerang Jaringan (MITM / Proxy / Log Server):** Memantau lalu lintas jaringan atau mencoba menangkap parameter sensitif dari URL/HTTP.
3. **Pengirim Payload Eksternal (FCM / Deep Link):** Mengirim payload route tidak valid melalui notifikasi.
4. **Kesalahan Siklus Hidup Aplikasi Internal:** Proses logout menghapus seluruh key di `FlutterSecureStorage`.

---

## 3. Trust Boundary & Alur Data

```mermaid
flowchart LR
    User["User Input\n(Login, Notes, Chat, API Key)"] -->|TB1: UI Validation| App["Campus Notify App\n(Flutter / Riverpod)"]
    App -->|TB2: Isolated Secure Storage| SecureStorage["FlutterSecureStorage\n(access_token, refresh_token, ai_api_key)"]
    App -->|TB2: Local DB| SQLite["SQLite (campus_notes.db)\n(Unencrypted)"]
    App -->|TB3: HTTPS + Header x-goog-api-key| Gemini["Google Gemini API\n(generativelanguage.googleapis.com)"]
    App -->|TB3: Placeholder HTTPS| MockAPI["Dio BaseURL\n(example-campus-api.test)"]
    FCM["Firebase Cloud Messaging"] -->|TB4: Route Sanitization| App
```

- **TB1 (UI → Domain):** Validasi input (`isValidNoteTitle`, `AiService.ask` non-empty check).
- **TB2 (App → Penyimpanan Perangkat):** `FlutterSecureStorage` dengan isolasi key pada `TokenStore.clear()`, `android:allowBackup="false"`, dan SQLite lokal untuk catatan.
- **TB3 (App → Layanan Eksternal):** Komunikasi HTTPS dengan `cleartextTrafficPermitted="false"` (`network_security_config.xml`) dan pengiriman API key melalui header `x-goog-api-key`.
- **TB4 (Eksternal → Navigasi):** Sanitasi route notifikasi/deep link via `routeFromPath` (`lib/core/format.dart`).

---

## 4. Analisis Ancaman (STRIDE), Mitigasi Terpasang, & Risiko Tersisa

| Aset | Kategori STRIDE | Ancaman | Mitigasi yang Telah Diterapkan | Risiko yang Masih Tersisa |
|---|---|---|---|---|
| **A-01 (Gemini API Key)** | **Information Disclosure** | Eksposur API key melalui query URL (`?key=...`) pada log proxy/jaringan. | Dipindahkan ke HTTP header `'x-goog-api-key'` (`lib/ai/ai_service.dart`), teruji pada `test/chat_ai_test.dart`. | **Tetap ada di sisi klien:** API key tetap dapat diekstrak dari aplikasi klien jika perangkat dikompromikan; mitigasi penuh membutuhkan backend proxy. |
| **A-01 & A-02 (Secure Storage)** | **Integrity / DoS** | `TokenStore.clear()` menghapus seluruh isi `FlutterSecureStorage` (`deleteAll()`). | Diubah menjadi `delete(key: _accessKey)` dan `delete(key: _refreshKey)` (`token_store.dart`), teruji pada `test/token_store_test.dart`. | File legacy tidak terpakai `lib/data/token_store.dart` tetap dibiarkan tidak diimpor. |
| **A-02 (Auth Simulasi)** | **Spoofing / Elevation of Privilege** | `AuthRepositoryImpl.login()` menerima kredensial mock secara lokal tanpa verifikasi server. | Belum ada kontrol server. | **Open (Butuh Backend):** Membutuhkan autentikasi server nyata (OAuth2/Firebase Auth/JWT). |
| **A-03 & A-02 (Backup Android)** | **Information Disclosure** | Ekstraksi data aplikasi melalui fitur backup Android. | `android:allowBackup="false"` ditambahkan pada `AndroidManifest.xml`. | Database SQLite `campus_notes.db` lokal belum terenkripsi (tidak untuk menyimpan kredensial). |
| **A-04 (Log Aplikasi)** | **Information Disclosure** | `debugPrint` aktif di build non-debug (`main.dart`, `push_service.dart`). | Seluruh `debugPrint` dibungkus melalui `logDebug()` (`lib/core/debug_log.dart`) dengan guard `kDebugMode`. | Perilaku runtime build release belum diverifikasi langsung di perangkat fisik. |
| **A-05 (Komunikasi & Binary)** | **Tampering / Info Disclosure** | Cleartext HTTP traffic dan APK release tanpa minification/obfuscation. | `android:usesCleartextTraffic="false"`, `network_security_config.xml` (`cleartextTrafficPermitted="false"`), serta `isMinifyEnabled = true` & `isShrinkResources = true` (`build.gradle.kts`). | Release signing masih memakai **debug signing**; belum ada certificate pinning (tidak ada backend produksi); APK R8 belum diuji runtime di perangkat. |
| **A-04 (Deep Link FCM)** | **Tampering** | Navigasi ke route tidak valid dari payload notifikasi. | `routeFromPath()` (`lib/core/format.dart`) dengan allowlist route. | Terkendali. |
