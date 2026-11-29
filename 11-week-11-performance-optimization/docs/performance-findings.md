# Performance Findings — Campus Notify (Minggu 11)

Dokumen ini mencatat hasil **baseline profiling** dan audit kode sebelum optimasi diterapkan pada proyek `campus_notify` (`11-week-11-performance-optimization`).

## 1. Baseline Profiling (Before)

- **Screenshot:** `screenshots/before-profile.png`
- **DevTools Performance (Flutter frames):**
  - Engine: Impeller
  - Rata-rata FPS: **55 FPS (average)** (di bawah target 60 FPS)
  - Frame budget target: **16.67 ms** (60 FPS)
  - Temuan visual pada Frame Chart: terdapat banyak bar **Jank (slow frame)** berwarna merah/oranye yang melewati garis 17 ms hingga ~27+ ms (antara lain pada frame 11, 14, 15, 16, 20, 21, 22, 26, 29, 31, 35, 38, 40, 42, 43), baik pada **UI Thread** maupun **Raster Thread**.
- **Catatan Environment:** Pengukuran awal pada screenshot `before-profile.png` masih menunjukkan banner *debug mode* di DevTools. Verifikasi *after* akan dilakukan menggunakan `flutter run --profile` agar perbandingan akurat tanpa overhead debug.

## 2. Identifikasi Masalah dari Audit Kode (`lib/`)

### Masalah 1: Widget Rebuild Berlebih akibat `ref.watch` Tanpa `.select()`
- **Lokasi:**
  - `lib/features/chat/presentation/chat_screen.dart` (`ChatScreen.build`, baris 98)
  - `lib/features/auth/presentation/pages/login_page.dart` (`LoginPage.build`, baris 47)
- **Penyebab:**
  - `ChatScreen` melakukan `ref.watch(chatProvider)` pada seluruh `ChatState`. Setiap kali `isLoading` atau `hasApiKey` berubah, seluruh pohon widget (`Scaffold`, `AppBar`, `ListView.builder`, dan input bar) ikut di-rebuild.
  - `LoginPage` melakukan `ref.watch(authStateProvider)` padahal UI hanya membutuhkan status `isLoading` untuk menonaktifkan tombol dan menampilkan indikator loading.
- **Dampak:** Beban kerja **UI Thread** meningkat saat state berubah, berkontribusi pada spike frame time (>16.67 ms).

### Masalah 2: Helper Method UI Belum Diekstrak ke Widget Terpisah & Tanpa `RepaintBoundary`
- **Lokasi:**
  - `lib/features/chat/presentation/chat_screen.dart` (`_buildMessageItem`, `_buildInputBar`)
  - `lib/features/notes/presentation/pages/notes_page.dart` (`NotesList`)
- **Penyebab:**
  - Item pesan di `ChatScreen` dirender menggunakan method `_buildMessageItem(message)` yang memanggil `Theme.of(context)` berulang kali dan tidak dibungkus `RepaintBoundary`.
  - `NotesList` langsung merender `ListTile` di dalam `itemBuilder` tanpa widget item terpisah maupun `RepaintBoundary`.
  - Indikator loading animasi (`CircularProgressIndicator`) tidak diisolasi dengan `RepaintBoundary`, sehingga berpotensi memicu repaint pada layer di sekitarnya.
- **Dampak:** Pekerjaan **Raster Thread** dan layout/paint menjadi lebih berat saat scrolling cepat atau saat animasi aktif.

### Masalah 3: Tidak Ada Caching & Pagination pada Repository dan Network Client
- **Lokasi:**
  - `lib/features/notes/data/repositories/note_repository_impl.dart` (`fetchNotes`)
  - `lib/features/notes/presentation/pages/notes_page.dart` (`NotesList`)
  - `lib/data/api_client.dart` (`buildApiClient`)
- **Penyebab:**
  - `NoteRepositoryImpl.fetchNotes()` selalu menjalankan query penuh `db.query('notes', orderBy: 'updated_at DESC')` ke SQLite tanpa in-memory cache (*stale-while-revalidate*) maupun dukungan pagination (`limit`/`offset`).
  - `buildApiClient()` pada `Dio` belum mengonfigurasi timeout (`connectTimeout`, `receiveTimeout`), belum memiliki cache interceptor untuk request `GET`, dan belum memiliki retry interceptor untuk error jaringan sementara.
- **Dampak:** Query/request berulang memakan waktu I/O dan memicu rebuild/reload penuh ketika jumlah data bertambah.

## 3. Rencana Optimasi yang Akan Diterapkan
1. **Riverpod `.select()` & Isolasi Consumer:** Memecah `ref.watch` di `ChatScreen` dan `LoginPage` agar hanya mendengarkan field spesifik (`isLoading`, `hasApiKey`, `messages`).
2. **Ekstrak Widget + `const` + `RepaintBoundary`:** Mengekstrak `_ChatMessageBubble`, `_ChatInputBar`, `_ChatLoadingIndicator`, dan `_NoteTile` menjadi `StatelessWidget` terpisah dengan `RepaintBoundary` dan `const` constructor.
3. **Pagination & Repository Cache:** Menambahkan pagination (`limit`/`offset`) dan in-memory cache pada `NoteRepositoryImpl` serta dukungan *load more* di `NotesPage`.
4. **Network Optimization (`Dio`):** Menambahkan `BaseOptions` timeout, `CacheInterceptor` (in-memory TTL cache untuk `GET`), dan `RetryInterceptor` pada `buildApiClient`.
