# Risk Register — Campus Notify (Week 15)

Dokumen ini mencatat daftar risiko keamanan pada proyek `15-week-15-secure-mobile-development/` sebelum perbaikan *hardening* diterapkan.

---

## 1. Kriteria Penilaian Risiko

- **Kemungkinan (*Likelihood*):**
  - **Tinggi:** Mudah terjadi dalam penggunaan normal atau langsung terekspos tanpa prasyarat khusus.
  - **Sedang:** Membutuhkan kondisi tertentu (misalnya akses logcat, backup perangkat, atau proxy jaringan).
  - **Rendah:** Membutuhkan skenario khusus/kompleks untuk dieksploitasi.
- **Dampak (*Impact*):**
  - **Tinggi:** Berdampak pada kebocoran API key/kredensial atau akses tidak sah ke fitur/akun.
  - **Sedang:** Berdampak pada kebocoran data lokal, hilangnya konfigurasi pengguna, atau konfigurasi aplikasi tidak standar.
  - **Rendah:** Dampak terbatas pada kenyamanan atau informasi operasional minor.
- **Tingkat Risiko:** Kombinasi Kemungkinan × Dampak (**Tinggi**, **Sedang**, **Rendah**).

---

## 2. Daftar Risiko (Risk Register)

| ID | Risiko | Aset Terdampak | Kemungkinan | Dampak | Tingkat Risiko | Rekomendasi Mitigasi | Prioritas |
|---|---|---|---|---|---|---|---|
| **R-01** | Gemini API key dikirim melalui query parameter URL (`?key=...`) pada `AiService` | Gemini API Key (`ai_api_key`) | Sedang | Tinggi | **Tinggi** | Pindahkan ke header `x-goog-api-key` dan pastikan error tidak mencetak key. *(Lingkup aplikasi)* | **P1 — Tinggi** |
| **R-02** | `AndroidManifest.xml` belum menonaktifkan `allowBackup` dan `usesCleartextTraffic` serta belum memiliki `network_security_config.xml` | Data Lokal, Lalu Lintas Jaringan | Sedang | Sedang | **Sedang** | Set `android:allowBackup="false"`, `android:usesCleartextTraffic="false"`, dan tambah `network_security_config.xml`. *(Lingkup aplikasi)* | **P1 — Tinggi** |
| **R-03** | `TokenStore.clear()` memanggil `deleteAll()` sehingga ikut menghapus `ai_api_key` saat logout | `FlutterSecureStorage` (`ai_api_key`, token) | Tinggi | Rendah–Sedang | **Sedang** | Ganti `deleteAll()` menjadi `delete(key: _accessKey)` dan `delete(key: _refreshKey)`. *(Lingkup aplikasi)* | **P2 — Sedang** |
| **R-04** | Pemanggilan `debugPrint` di `main.dart` dan `push_service.dart` tidak dibatasi `kDebugMode` | Log Aplikasi / Token Preview | Sedang | Rendah–Sedang | **Sedang** | Bungkus dengan helper logging yang hanya aktif pada `kDebugMode`. *(Lingkup aplikasi)* | **P2 — Sedang** |
| **R-05** | Build release belum mengaktifkan R8/minification (`isMinifyEnabled`) dan masih memakai debug signing | Binary APK / AAB Release | Sedang | Sedang | **Sedang** | Aktifkan `isMinifyEnabled = true` & `isShrinkResources = true` (verifikasi build); gunakan release keystore saat rilis publik. *(Lingkup aplikasi & rilis)* | **P2 — Sedang** |
| **R-06** | Autentikasi masih berupa mock lokal (`AuthRepositoryImpl`) dan `Dio` memakai URL placeholder (`example-campus-api.test`) | Sesi Autentikasi & Integritas API | Tinggi *(jika produksi)* | Tinggi | **Tinggi** *(Terbatas konteks simulasi)* | Integrasikan backend autentikasi nyata (OAuth2/Firebase Auth) dan server API produksi. *(Membutuhkan backend/infrastruktur)* | **P3 — Dependensi Backend** |
| **R-07** | Database SQLite lokal (`campus_notes.db`) tidak terenkripsi | Catatan Lokal (`sqflite`) | Rendah | Sedang | **Rendah–Sedang** | Catat sebagai keterbatasan; hindari menyimpan data rahasia di catatan atau gunakan SQLCipher jika diperlukan. *(Lingkup lanjutan)* | **P3 — Rendah** |

---

## 3. Pemisahan Lingkup Perbaikan

1. **Dapat Diperbaiki Langsung di Aplikasi Saat Ini (Tahap 3):** `R-01`, `R-02`, `R-03`, `R-04`, dan konfigurasi minification pada `R-05`.
2. **Membutuhkan Backend / Infrastruktur Produksi (Di Luar Lingkup Aplikasi Saat Ini):** `R-06` (server autentikasi nyata, HTTPS API produksi, dan certificate pinning) serta signing keystore produksi untuk Play Store.
