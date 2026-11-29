# Performance Optimization Report — Campus Notify (Minggu 11)

Laporan ini mendokumentasikan hasil profiling *before* dan *after*, temuan bottleneck, teknik optimasi yang diterapkan, hasil verifikasi, serta refleksi teknis pada aplikasi **Campus Notify**.

---

## 1. Baseline Metrics (*Before*)

- **Sumber:** `screenshots/before-profile.png` (Flutter DevTools — Tab Performance, Engine: Impeller)
- **Rata-rata FPS:** `55 FPS (average)`
- **Jumlah Slow Frame (Jank > 16,67 ms) pada jendela grafik yang terlihat (frame 11–46):** **15 frame** dari 36 frame terlihat mengalami jank (melewati garis batas 17 ms), dengan lonjakan puncak mencapai **~27–33 ms** pada frame 11, 15, dan 16.
- **Karakteristik:** Terjadi spike baik pada **UI Thread** (build/layout) maupun **Raster Thread** (paint/rasterize).

![Before Optimization](../screenshots/before-profile.png)

---

## 2. Temuan dari Profiling & Audit Kode

Ringkasan lengkap temuan tertulis pada [performance-findings.md](performance-findings.md):
1. **Widget Rebuild Berlebih (`ChatScreen`, `LoginPage`):** Penggunaan `ref.watch(chatProvider)` dan `ref.watch(authStateProvider)` tanpa `.select()` memicu rebuild seluruh halaman saat hanya satu properti (seperti `isLoading` atau `hasApiKey`) berubah.
2. **Helper Method & Kurangnya Isolasi Paint (`ChatScreen`, `NotesList`):** Item daftar pesan dan catatan belum diekstrak menjadi `StatelessWidget` terpisah dengan `ValueKey` dan `RepaintBoundary`, sehingga perubahan satu komponen atau animasi `CircularProgressIndicator` berpotensi memicu repaint area sekitarnya.
3. **Belum Ada Caching & Pagination (`NoteRepositoryImpl`, `NotesList`, `api_client.dart`):**
   - `NoteRepositoryImpl.fetchNotes()` selalu melakukan query penuh ke SQLite tanpa in-memory cache maupun dukungan pagination (`limit`/`offset`).
   - `buildApiClient()` pada `Dio` belum memiliki timeout, cache interceptor untuk `GET`, dan retry interceptor untuk error jaringan sementara.

---

## 3. Optimasi yang Diterapkan & Alasan Pemilihan

### A. Riverpod `.select()` & Isolasi `Consumer`
- **File:** `lib/features/chat/presentation/chat_screen.dart`, `lib/features/auth/presentation/pages/login_page.dart`
- **Alasan:** Membatasi lingkup rebuild hanya pada widget yang benar-benar bergantung pada field tertentu (`messages`, `isLoading`, `hasApiKey`), sehingga perubahan status loading tidak me-rebuild seluruh `ListView` atau `AppBar`.

### B. Ekstraksi Widget, `const`, `ValueKey`, dan `RepaintBoundary`
- **File:** `lib/features/chat/presentation/chat_screen.dart` (`_ChatMessageBubble`, `_ChatInputBar`, `_TypingIndicator`), `lib/features/notes/presentation/pages/notes_page.dart` (`_NoteTile`)
- **Alasan:** Memisahkan item list ke class widget terpisah memungkinkan Flutter melakukan reuse element secara optimal dengan `ValueKey`, sementara `RepaintBoundary` mengisolasi lapisan raster agar animasi loading atau update satu item tidak memicu repaint seluruh layar.

### C. In-Memory Cache & Lazy Pagination pada Notes
- **File:** `lib/features/notes/data/repositories/note_repository_impl.dart`, `lib/features/notes/presentation/pages/notes_page.dart`
- **Alasan:** Menambahkan in-memory TTL cache (30 detik) dengan invalidasi otomatis pada `addNote()`, menyediakan `fetchNotesPage()` (`LIMIT`/`OFFSET`), serta merender daftar catatan secara bertahap per 20 item menggunakan `ScrollController` (dengan `dispose()` yang bersih) agar scroll tetap ringan saat data membesar.

### D. Network Caching & Retry Interceptor pada `Dio`
- **File:** `lib/data/api_client.dart`
- **Alasan:** Menambahkan `connectTimeout` (10 detik), `receiveTimeout` (15 detik), header `Accept-Encoding: gzip, deflate`, `_GetCacheInterceptor` (TTL 60 detik, maksimal 50 entri, otomatis dibersihkan saat mutasi `POST`/`PUT`/`PATCH`/`DELETE`), serta retry otomatis hingga 2 kali untuk error sementara (`timeout`, `connectionError`, `5xx`) pada request `GET`.

---

## 4. Hasil Verifikasi (*After*)

- **Sumber:** `screenshots/after-profile.png` (Flutter DevTools — Tab Performance, Engine: Impeller)
- **Rata-rata FPS:** `54 FPS (average)` pada keseluruhan sesi observasi
- **Jumlah Slow Frame (Jank > 16,67 ms) pada jendela grafik yang terlihat (frame 447–462):** Turun drastis menjadi hanya **1 frame** (frame 448 di batas ~17 ms pada Raster Thread) dari 16 frame terlihat, dengan **0 UI Thread jank frame**.
- **Frame Time UI Thread:** Seluruh frame pada UI Thread berada di bawah ~12 ms (mayoritas di rentang **3–10 ms**), jauh di bawah anggaran frame 16,67 ms untuk 60 FPS.

![After Optimization](../screenshots/after-profile.png)

| Metrik (Jendela Grafik DevTools) | Before | After | Perubahan |
|---|---|---|---|
| Slow Frame (Jank > 17 ms) | 15 dari 36 frame (~41,7%) | 1 dari 16 frame (~6,3%) | Penurunan jank signifikan |
| UI Thread Spike Maksimum | ~33 ms | ~12 ms | Stabil di bawah 16,67 ms |
| `flutter analyze` | 0 issues | 0 issues | Tetap bersih |
| `flutter test` | 27/27 passed | 27/27 passed | Seluruh test lulus |

---

## 5. Refleksi

1. **Optimasi mana yang memberikan dampak terbesar dan mengapa?**
   Penggunaan **Riverpod `.select()`** dan **ekstraksi widget + `RepaintBoundary`** memberikan dampak paling langsung pada UI/Raster Thread karena mencegah `ListView` dan subtree statis ikut ter-rebuild dan ter-repaint setiap kali state loading atau input berubah.
2. **Bagaimana Anda memverifikasi bahwa optimasi benar-benar bekerja (bukan placebo)?**
   Dengan membandingkan **Flutter DevTools Frame Chart** sebelum dan sesudah perubahan pada skenario interaksi yang sama, terlihat bahwa jumlah frame di atas batas 16,67 ms turun dari 15 frame menjadi hanya 1 frame tipis di batas 17 ms, serta seluruh bar UI Thread berada di bawah 12 ms. Selain itu, `flutter analyze` dan `flutter test` dijalankan ulang untuk memastikan tidak ada regresi fungsional.
3. **Trade-off apa yang Anda hadapi (misalnya kompleksitas kode vs performa)?**
   Penambahan in-memory cache di repository dan `Dio` memerlukan manajemen konsistensi data (seperti invalidasi cache saat `addNote` atau request mutasi `POST`/`PUT`/`PATCH`/`DELETE`), serta pemecahan widget dengan `Consumer` membuat struktur file UI sedikit lebih panjang dibanding `ref.watch` tunggal.
4. **Kapan sebaiknya optimasi premature dihindari?**
   Optimasi yang menambah kompleksitas (seperti custom caching, isolate, atau membagi-bagi widget kecil secara berlebihan) sebaiknya dihindari sebelum ada **hasil profiling nyata** yang membuktikan bagian tersebut adalah bottleneck. Menulis kode yang bersih dan memakai praktik standar (`const`, `ListView.builder`, `dispose()`) sudah cukup sebagai langkah awal sebelum melakukan optimasi mendalam.
