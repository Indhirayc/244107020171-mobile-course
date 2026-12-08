# 13-week-13-ci-cd-automation: CI/CD dan Otomatisasi Pipeline

**Mata Kuliah:** Pemrograman Mobile  
**Jurusan / Program Studi:** Teknologi Informasi / D-IV Teknik Informatika  
**Politeknik Negeri Malang**

---

## 🎯 Tujuan Pembelajaran

Setelah menyelesaikan praktikum Minggu 13 ini, mahasiswa mampu:
1. Menjelaskan alur **CI/CD** dari commit/pull request hingga menghasilkan artefak aplikasi yang dapat ditinjau;
2. Membuat workflow **GitHub Actions** untuk menjalankan format (`dart format`), analisis statis (`flutter analyze --fatal-infos`), pengujian (`flutter test --coverage`), serta build Android (`APK` dan `AAB`);
3. Menyimpan artefak hasil build (`app-release.apk` dan `app-release.aab`) menggunakan `actions/upload-artifact@v4`;
4. Menerapkan *semantic versioning* dan memahami batasan keamanan penyimpanan *secrets* pada pipeline.

---

## 🏛️ Arsitektur Pipeline CI/CD

Workflow didefinisikan pada [.github/workflows/flutter-ci.yml](../.github/workflows/flutter-ci.yml) dengan hak akses minimum (`contents: read`) dan `concurrency` agar run lama pada branch yang sama otomatis dibatalkan saat ada commit baru:

```mermaid
flowchart LR
    Trigger["Push / Pull Request\n(master, develop)"] --> Checkout["Checkout & Setup Flutter\n(channel: stable)"]
    Checkout --> PubGet["flutter pub get"]
    PubGet --> Format["dart format\n--set-exit-if-changed"]
    Format --> Analyze["flutter analyze\n--fatal-infos"]
    Analyze --> Test["flutter test\n--coverage"]
    Test --> BuildAPK["flutter build apk\n--release"]
    BuildAPK --> BuildAAB["flutter build appbundle\n--release"]
    BuildAAB --> Artifact["Upload Artifact\n(android-builds, 7 hari)"]
```

---

## 🛠️ Konfigurasi & Pemeriksaan Pipeline

### 1. Pemeriksaan Otomatis yang Dijalankan
| Tahap | Perintah | Fungsi |
|---|---|---|
| **Dependencies** | `flutter pub get` | Mengunduh dependensi proyek |
| **Format Check** | `dart format --output=none --set-exit-if-changed .` | Memastikan seluruh kode sesuai standar format Dart |
| **Static Analysis** | `flutter analyze --fatal-infos` | Memastikan 0 error, 0 warning, dan 0 info lint |
| **Automated Tests** | `flutter test --coverage` | Menjalankan **34** unit & widget test sekaligus menghasilkan `lcov.info` |
| **Android Build** | `flutter build apk --release` & `flutter build appbundle --release` | Menghasilkan artefak APK dan AAB rilis |
| **Artifact Upload** | `actions/upload-artifact@v4` | Menyimpan `app-release.apk` dan `app-release.aab` selama 7 hari |

### 2. Versioning (*Semantic Versioning*)
- **Versi Saat Ini (`pubspec.yaml`):** `1.1.0+2` (versi fitur minor `1.1.0`, build number `2`).
- **Rencana Versi Berikutnya:**
  - Perbaikan bug kecil (*patch*): `1.1.1+3`
  - Penambahan fitur baru (*minor*): `1.2.0+4`
  - Rilis produksi ditandai dengan Git tag (misalnya `v1.1.0`) setelah pipeline lulus.

### 3. Risiko Keamanan yang Masih Perlu Ditangani
- **Signing Keystore Produksi:** Build `release` saat ini belum menggunakan keystore produksi bertanda tangan. Sebelum rilis ke Google Play, keystore (`.jks`) dan kredensial (`KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) harus disimpan di **GitHub Actions Secrets** dan hanya diinjeksikan pada workflow rilis yang dibatasi (bukan pada `pull_request`).
- **Konfigurasi Klien (`--dart-define`):** Nilai yang dikompilasi ke dalam APK/AAB melalui `--dart-define` tetap dapat diekstrak dari biner klien, sehingga tidak boleh digunakan untuk menyimpan secret server privat.
- **Pull Request Eksternal (Fork):** PR dari fork tidak memiliki akses ke GitHub Secrets repository.

---

## 📸 Dokumentasi Tangkapan Layar (Screenshots)

### Hasil Eksekusi GitHub Actions (`Flutter CI` #2 — Status: Success, 1 Artifact)
![GitHub Actions Flutter CI](screenshots/github-actions-ci.png)

---

## 🧪 Hasil Verifikasi Lokal

Seluruh pemeriksaan CI telah diverifikasi secara lokal pada folder `13-week-13-ci-cd-automation/`:
- `dart format --output=none --set-exit-if-changed .`: **0 perubahan** (semua 41 file terformat rapi).
- `flutter analyze --fatal-infos`: **No issues found!**
- `flutter test --coverage`: **All tests passed!** (**34/34** unit & widget tests lulus).

---

## 💡 Refleksi

1. **Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?**
   Perbedaan format kode antar file (`dart format`), pelanggaran aturan lint/info (`flutter analyze --fatal-infos`), serta regresi logika maupun UI pada `NotesPage` (`flutter test`) dapat langsung terdeteksi sebelum kode masuk ke branch utama.
2. **Informasi apa yang Anda butuhkan untuk menyelidiki build yang gagal?**
   Nama step yang gagal pada tab **Actions**, log output lengkap dari step tersebut (misalnya stack trace test atau error Gradle/Android SDK), hash commit pemicu, serta versi Flutter/channel yang digunakan runner.
3. **Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?**
   Peninjauan kode (*code review*) pada Pull Request, verifikasi signing keystore produksi, pemeriksaan izin Android (`AndroidManifest.xml`), serta pengujian manual langsung di perangkat fisik sebelum APK/AAB diunggah ke Play Store.
