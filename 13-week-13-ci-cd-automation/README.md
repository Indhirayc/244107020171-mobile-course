# 12-week-12-testing-quality-assurance: Pengujian & Jaminan Kualitas

**Mata Kuliah:** Pemrograman Mobile  
**Jurusan / Program Studi:** Teknologi Informasi / D-IV Teknik Informatika  
**Politeknik Negeri Malang**

---

## 🎯 Tujuan Pembelajaran

Setelah menyelesaikan praktikum Minggu 12 ini, mahasiswa mampu:
1. Menentukan bagian aplikasi yang perlu diuji menggunakan pengujian **unit**, **widget**, dan **integrasi**;
2. Menulis pengujian unit untuk logika bisnis dan kasus tepi menggunakan pola **Arrange, Act, Assert**;
3. Memisahkan dependensi data melalui abstraksi repository dan **fake repository** agar pengujian berjalan deterministik tanpa jaringan/database nyata;
4. Menguji tampilan serta interaksi pengguna pada widget Flutter (`pumpWidget`, `find`, `enterText`, `tap`, `pumpAndSettle`);
5. Menjalankan pengujian integrasi serta menggunakan laporan cakupan kode (`flutter test --coverage`) sebagai bahan evaluasi.

---

## 🏛️ Strategi & Arsitektur Pengujian

Pengujian pada fitur utama **Catatan (`Notes`)** di aplikasi **Campus Notify** dibagi menjadi tiga lapisan:

```mermaid
flowchart TD
    subgraph Unit["Unit Tests (Cepat & Terisolasi)"]
        Validator["isValidNoteTitle()\n(Valid, Kosong, Spasi, Newline)"]
        UseCase["AddNote & GetNotes\n(FakeNoteRepository: Sukses & Failure)"]
    end

    subgraph Widget["Widget Tests (UI & Interaksi)"]
        NotesPage["NotesPage\n(ProviderScope + FakeNoteRepository)"]
        States["Empty State, Error + Retry,\nInvalid Input, Add Success"]
    end

    subgraph Integration["Integration Test (End-to-End)"]
        AppTest["integration_test/app_test.dart\n(Alur Tambah Catatan Lengkap)"]
    end

    Unit --> Widget --> Integration
```

---

## 🛠️ Skenario & Implementasi Pengujian

### 1. Skenario Pengujian Fitur Catatan (`Notes`)
- **Skenario Normal (Sukses):** Pengguna membuka `NotesPage` dalam kondisi kosong (`Belum ada catatan.`), menekan FAB tambah catatan, mengisi judul dan isi valid, menekan **Simpan**, lalu catatan baru tampil di daftar.
- **Kasus Tepi (Edge Case):** Pengguna memasukkan judul kosong (`""`), hanya spasi (`"   "`), atau whitespace (`"\n\t "`). Validasi `isValidNoteTitle` menolak input dan menampilkan pesan `"Judul catatan tidak boleh kosong"` tanpa menutup dialog.
- **Skenario Kegagalan (Failure & Recovery):** Saat `NoteRepository` mengembalikan `LocalFailure`, halaman menampilkan pesan error beserta tombol **Coba Lagi** (`notes-retry-button`). Setelah kondisi repository pulih dan tombol ditekan, daftar catatan berhasil dimuat.

### 2. Pemisahan Dependensi dengan Fake Repository
- `test/notes_validation_and_fake_test.dart` menguji `isValidNoteTitle`, `AddNote`, dan `GetNotes` menggunakan `FakeNoteRepository` (implementasi `NoteRepository` di memori yang dapat dikontrol untuk skenario sukses maupun `LocalFailure`).
- `test/notes_page_widget_test.dart` menguji `NotesPage` menggunakan `ProviderScope(overrides: [noteRepositoryProvider.overrideWithValue(...)])` sehingga UI teruji penuh tanpa ketergantungan SQLite atau jaringan.

### 3. Pengujian Integrasi
- `integration_test/app_test.dart` menggunakan `IntegrationTestWidgetsFlutterBinding.ensureInitialized()` untuk menguji alur pengguna menambah catatan baru dari awal hingga tampil di daftar.

### 4. Temuan Bug dari Pengujian (Regresi yang Dicegah)
Saat `test/notes_page_widget_test.dart` dijalankan pertama kali, pengujian widget berhasil menangkap bug nyata pada `NotesPage._showAddNoteDialog`:
- `TextEditingController` di-`dispose()` tepat setelah `await showDialog(...)` selesai saat animasi pop dialog masih berjalan, serta `Column` di dalam `AlertDialog` mengalami overflow pada viewport sempit.
- **Perbaikan:** Dialog diekstrak menjadi `_AddNoteDialog` (`ConsumerStatefulWidget`) dengan `SingleChildScrollView` yang mengelola `dispose()` controller secara aman di dalam lifecycle `State`.

---

## 📸 Dokumentasi Tangkapan Layar (Screenshots)

### 1. Hasil `flutter analyze`
![Flutter Analyze](screenshots/flutter-analyze.png)

### 2. Hasil `flutter test --coverage`
![Flutter Test Coverage](screenshots/flutter-test-coverage.png)

---

## 🧪 Hasil Pengujian, Analisis, dan Cakupan

### 1. `flutter analyze`
- Hasil: **No issues found!**

### 2. `flutter test --coverage`
- Hasil: **All tests passed!** (**34/34** unit & widget tests lulus).
- Cakupan kode (`coverage/lcov.info`): **320 / 904 baris (35.4%)**.

### 3. `flutter test integration_test/app_test.dart -d <device_id>`
- Perintah yang dijalankan pada lingkungan lokal:
  ```powershell
  flutter test integration_test/app_test.dart -d windows
  ```
- **Kendala yang ditemukan:** Eksekusi pada target `windows` gagal pada tahap build karena perangkat belum memiliki Visual Studio C++ toolchain (`Unable to find suitable Visual Studio toolchain`).
- **Solusi pada perangkat Android/Emulator:** Jalankan dengan device Android aktif menggunakan:
  ```powershell
  flutter test integration_test/app_test.dart -d <android_device_id>
  ```

---

## 💡 Refleksi

1. **Bug apa yang paling mungkin terlewat tanpa pengujian yang Anda tulis?**
   Bug lifecycle `TextEditingController` yang ter-`dispose()` sebelum animasi `AlertDialog` selesai serta potensi overflow pada dialog saat viewport sempit. Bug seperti ini sering tidak langsung terlihat saat pengujian manual cepat, tetapi langsung terdeteksi oleh `flutter_test` melalui `pumpAndSettle()`.
2. **Bagian mana yang perlu fake, dan bagaimana fake itu membuat pengujian lebih konsisten?**
   Layer `NoteRepository` (yang aslinya mengakses SQLite) perlu diganti dengan `FakeNoteRepository` pada pengujian unit dan widget. Dengan fake di memori, pengujian berjalan jauh lebih cepat, tidak terpengaruh sisa data dari tes sebelumnya, dan memudahkan simulasi error (`LocalFailure`) secara deterministik.
3. **Apa perbedaan nilai yang diberikan pengujian widget dan pengujian integrasi pada fitur Anda?**
   Pengujian **widget** memberikan umpan balik sangat cepat untuk memverifikasi rendering state (kosong, error, retry, validasi input) secara terisolasi per layar, sedangkan pengujian **integrasi** memastikan seluruh bagian (binding aplikasi, state provider, dialog, dan pembaruan daftar) bekerja selaras dalam satu alur pengguna yang utuh.
