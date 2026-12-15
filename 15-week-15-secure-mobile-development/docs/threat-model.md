# Threat Model — Campus Notify (Week 15)

Dokumen ini memodelkan ancaman (*threat modeling*) pada aplikasi **Campus Notify** (`15-week-15-secure-mobile-development/`) berdasarkan kondisi kode dan konfigurasi aktual sebelum *hardening* diterapkan.

---

## 1. Aset yang Perlu Dilindungi

| ID Aset | Nama Aset | Lokasi Aktual di Kode | Sensitivitas |
|---|---|---|---|
| **A-01** | **Gemini API Key Pengguna (`ai_api_key`)** | `lib/ai/ai_service.dart` (`FlutterSecureStorage`) | Tinggi — kuota & akses API eksternal |
| **A-02** | **Sesi & Token Autentikasi (`access_token`, `refresh_token`)** | `lib/features/auth/data/datasources/token_store.dart`, `lib/data/token_store.dart` | Sedang–Tinggi *(saat ini masih token simulasi mock auth)* |
| **A-03** | **Database Catatan Lokal (`campus_notes.db`)** | `lib/features/notes/data/datasources/notes_database.dart` (`sqflite`) | Sedang — data catatan pengguna |
| **A-04** | **Konfigurasi & Token FCM + Deep Link Route** | `lib/messaging/push_service.dart`, `lib/routes.dart`, `lib/pages/debug_page.dart` | Rendah–Sedang |
| **A-05** | **Binary Aplikasi & Konfigurasi Release Android** | `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml` | Sedang–Tinggi |

---

## 2. Aktor & Sumber Ancaman

1. **Pengguna / Penyerang Lokal dengan Akses Fisik atau ADB:** Mengakses backup aplikasi (`allowBackup`), logcat sistem (`debugPrint`), atau melakukan *reverse engineering* APK.
2. **Penyerang Jaringan (MITM / Proxy / Log Server):** Memantau atau menyadap lalu lintas jaringan, atau menangkap query URL (`?key=...`) pada log proxy/server.
3. **Pengirim Payload Eksternal (FCM / Deep Link):** Mengirim payload route tidak valid melalui notifikasi untuk memicu navigasi yang tidak diinginkan.
4. **Pengembang / Kesalahan Konfigurasi Internal:** Menjalankan `deleteAll()` saat logout yang menghapus key fitur lain (`ai_api_key`), atau menggunakan debug signing di build rilis.

---

## 3. Trust Boundary & Alur Data

```mermaid
flowchart LR
    User["User Input\n(Login, Notes, Chat, API Key)"] -->|TB1: UI Validation| App["Campus Notify App\n(Flutter / Riverpod)"]
    App -->|TB2: Local Storage| SecureStorage["FlutterSecureStorage\n(access_token, refresh_token, ai_api_key)"]
    App -->|TB2: Local DB| SQLite["SQLite (campus_notes.db)\n(Unencrypted)"]
    App -->|TB3: HTTPS + ?key=| Gemini["Google Gemini API\n(generativelanguage.googleapis.com)"]
    App -->|TB3: Placeholder HTTPS| MockAPI["Dio BaseURL\n(example-campus-api.test)"]
    FCM["Firebase Cloud Messaging"] -->|TB4: Route Sanitization| App
```

- **TB1 (UI → Domain):** Validasi input (`isValidNoteTitle`, `AiService.ask` non-empty check).
- **TB2 (App → Penyimpanan Perangkat):** `FlutterSecureStorage` untuk kredensial/key, `sqflite` untuk catatan, dan potensi backup Android jika `allowBackup` tidak dinonaktifkan.
- **TB3 (App → Layanan Eksternal):** Komunikasi HTTPS ke Gemini API dan endpoint placeholder `Dio`.
- **TB4 (Eksternal → Navigasi):** Sanitasi route notifikasi/deep link via `routeFromPath` (`lib/core/format.dart`).

---

## 4. Analisis Ancaman (STRIDE)

*(Hanya kategori STRIDE yang relevan dengan arsitektur aktual aplikasi yang dicantumkan).*

| Aset | Kategori STRIDE | Ancaman Spesifik | Kemungkinan | Dampak | Mitigasi yang Relevan |
|---|---|---|---|---|---|
| **A-01 (Gemini API Key)** | **Information Disclosure** | API key dikirim lewat query parameter URL `?key=$apiKey` (`lib/ai/ai_service.dart:81`) sehingga berisiko tercatat di log proxy/jaringan/stack trace. | Sedang | Tinggi | Pindahkan pengiriman ke HTTP header `x-goog-api-key` dan pastikan error/log tidak mencetak API key. *(Catatan: key di klien tetap dapat diakses oleh pemilik perangkat atau aplikasi jika perangkat dikompromikan; mitigasi penuh memerlukan backend proxy).* |
| **A-01 & A-02 (Secure Storage)** | **Denial of Service / Integrity** | `TokenStore.clear()` memanggil `_storage.deleteAll()` (`token_store.dart:26`), sehingga logout ikut menghapus `ai_api_key` milik `AiService`. | Tinggi | Rendah–Sedang | Ganti `deleteAll()` menjadi `delete(key: _accessKey)` dan `delete(key: _refreshKey)`. |
| **A-02 (Auth Simulasi)** | **Spoofing / Elevation of Privilege** | `AuthRepositoryImpl.login()` (`auth_repository_impl.dart:14`) menerima email berkarakter `@` dan password ≥ 6 karakter secara lokal tanpa verifikasi server. | Tinggi *(jika dianggap produksi)* | Tinggi | **Membutuhkan backend autentikasi nyata** (Firebase Auth / OAuth2 / JWT server). Tidak dapat diselesaikan hanya dari sisi klien. |
| **A-03 & A-02 (Backup Android)** | **Information Disclosure** | `AndroidManifest.xml` tidak menyetel `android:allowBackup="false"`, sehingga secara default Android mengizinkan backup data aplikasi. | Sedang | Sedang | Tambahkan `android:allowBackup="false"` pada `<application>` di `AndroidManifest.xml`. |
| **A-04 (Log Aplikasi)** | **Information Disclosure** | 19 pemanggilan `debugPrint` di `main.dart` dan `push_service.dart` tidak dibatasi dengan `kDebugMode`, sehingga tetap menulis ke log sistem pada build non-debug. | Sedang | Rendah–Sedang | Bungkus logging dengan helper yang hanya aktif saat `kDebugMode == true` dan pastikan tidak pernah mencetak kredensial/PII. |
| **A-05 (Komunikasi & Binary)** | **Tampering / Info Disclosure** | `AndroidManifest.xml` belum menyetel `android:usesCleartextTraffic="false"` & `networkSecurityConfig`; `buildTypes.release` memakai debug signing dan belum mengaktifkan `isMinifyEnabled`. | Sedang | Sedang | Set `usesCleartextTraffic="false"` + `network_security_config.xml`; aktifkan R8/minification jika kompatibel; siapkan release keystore terpisah (di luar Git) sebelum distribusi publik. |
| **A-04 (Deep Link FCM)** | **Tampering** | Payload notifikasi mengarahkan ke route tidak sah. | Rendah | Rendah | **Sudah dimitigasi** oleh `routeFromPath()` (`lib/core/format.dart`) dengan allowlist route. |
