# Risk Register — Campus Notify (Week 15 — Post-Hardening)

Dokumen ini mencatat pembaruan status risiko pada proyek `15-week-15-secure-mobile-development/` setelah implementasi *hardening* **Tahap 3A–3C**.

---

## 1. Kriteria Penilaian Risiko

- **Kemungkinan (*Likelihood*):** Tinggi / Sedang / Rendah
- **Dampak (*Impact*):** Tinggi / Sedang / Rendah
- **Tingkat Risiko:** Kombinasi Kemungkinan × Dampak (**Tinggi**, **Sedang**, **Rendah**)

---

## 2. Daftar Risiko Terbaru (Post-Hardening)

| ID | Risiko | Aset Terdampak | Tingkat Risiko Awal | Status Setelah Hardening | Risiko Tersisa & Tindak Lanjut | Lingkup |
|---|---|---|---|---|---|---|
| **R-01** | Eksposur Gemini API Key via URL query parameter (`?key=...`) | Gemini API Key (`ai_api_key`) | **Tinggi** | **PARTIALLY MITIGATED** | Key dipindahkan ke header `x-goog-api-key` (`chat_ai_test.dart` lulus), namun key di klien tetap dapat diekstrak jika perangkat dikompromikan. Butuh backend proxy untuk mitigasi penuh. | Aplikasi + Backend |
| **R-02** | `AndroidManifest.xml` tidak menonaktifkan `allowBackup` & `usesCleartextTraffic` | Data Lokal, Lalu Lintas Jaringan | **Sedang** | **FIXED** *(Konfigurasi)* | `allowBackup="false"`, `usesCleartextTraffic="false"`, dan `network_security_config.xml` sudah diterapkan; tinggal uji runtime di perangkat. | Aplikasi |
| **R-03** | `TokenStore.clear()` menghapus `ai_api_key` saat logout (`deleteAll`) | `FlutterSecureStorage` | **Sedang** | **FIXED** | `clear()` hanya menghapus `access_token` dan `refresh_token` (`token_store_test.dart` lulus). | Aplikasi |
| **R-04** | Logging `debugPrint` aktif di build non-debug | Log Aplikasi / Token Preview | **Sedang** | **FIXED** *(Kode)* | Seluruh log di `main.dart` & `push_service.dart` dibungkus `logDebug()` (`kDebugMode`). | Aplikasi |
| **R-05** | Build release tanpa R8/minification dan memakai debug signing | Binary APK / AAB Release | **Sedang** | **PARTIALLY MITIGATED** | `isMinifyEnabled = true` & `isShrinkResources = true` aktif dan APK R8 berhasil dibangun (`51.8 MB`), namun **debug signing** masih digunakan dan runtime APK R8 belum diuji di perangkat. | Aplikasi + Infrastruktur Rilis |
| **R-06** | Mock authentication lokal & placeholder backend `example-campus-api.test` | Sesi Autentikasi & Integritas API | **Tinggi** *(jika produksi)* | **OPEN** | Membutuhkan backend autentikasi nyata, endpoint API produksi, serta certificate pinning pada server yang dapat diverifikasi. | Backend / Infrastruktur |
| **R-07** | Database SQLite lokal (`campus_notes.db`) tidak terenkripsi | Catatan Lokal (`sqflite`) | **Rendah–Sedang** | **OPEN** *(Diterima untuk non-secret)* | Tidak menyimpan kredensial di catatan; gunakan SQLCipher bila ke depan menyimpan data sensitif. | Aplikasi (Lanjutan) |
