# 11-week-11-performance-optimization: Optimasi Performa Aplikasi Mobile

**Mata Kuliah:** Pemrograman Mobile  
**Jurusan / Program Studi:** Teknologi Informasi / D-IV Teknik Informatika  
**Politeknik Negeri Malang**

---

## 🎯 Tujuan Pembelajaran

Setelah menyelesaikan praktikum Minggu 11 ini, mahasiswa mampu:
1. Menggunakan **Flutter DevTools** untuk melakukan profiling performa frame (UI & Raster Thread) dan memori;
2. Mengidentifikasi serta mengurangi *widget rebuild* yang tidak diperlukan pada aplikasi berbasis Riverpod;
3. Menerapkan *lazy loading*, *pagination*, isolasi repaint (`RepaintBoundary`), dan optimasi rendering daftar;
4. Mengoptimalkan jaringan dan akses data lokal dengan caching (*in-memory TTL cache*) serta *retry* untuk error sementara;
5. Memperbaiki bottleneck performa pada aplikasi **Campus Notify** dan memverifikasi hasilnya melalui perbandingan *before/after*.

---

## 🏛️ Arsitektur & Strategi Optimasi

Optimasi pada aplikasi **Campus Notify** difokuskan pada tiga lapisan utama tanpa mengubah kontrak Clean Architecture yang sudah ada:

```mermaid
flowchart TD
    subgraph UI["Presentation Layer (UI & Rebuild Optimization)"]
        ChatScreen["ChatScreen\n(Riverpod .select + Consumer)"]
        ChatBubble["_ChatMessageBubble\n(RepaintBoundary + ValueKey)"]
        NotesList["NotesList\n(Lazy Batching 20/page + _NoteTile)"]
        LoginPage["LoginPage\n(select isLoading)"]
    end

    subgraph Data["Data & Repository Layer"]
        NoteRepo["NoteRepositoryImpl\n(In-Memory TTL Cache 30s + LIMIT/OFFSET)"]
        ApiClient["Dio ApiClient\n(_GetCacheInterceptor 60s + Retry)"]
    end

    ChatScreen --> ChatBubble
    NotesList --> NoteRepo
    ApiClient -->|Cached GET / Retry Transient| Data
```

### Teknik Optimasi yang Diterapkan:
- **State & Rebuild Isolation:** Mengganti `ref.watch(provider)` menyeluruh dengan `ref.watch(provider.select(...))` dan `Consumer` terlokalisasi pada `ChatScreen` serta `LoginPage`.
- **Widget Extraction & `RepaintBoundary`:** Mengekstrak `_ChatMessageBubble`, `_ChatInputBar`, `_TypingIndicator`, dan `_NoteTile` sebagai `StatelessWidget` dengan `ValueKey` serta membungkusnya dengan `RepaintBoundary`.
- **Lazy Loading & Repository Caching:** Menambahkan in-memory cache (TTL 30 detik) dan `fetchNotesPage()` (`LIMIT`/`OFFSET`) di `NoteRepositoryImpl`, serta progressive batching per 20 item dengan `ScrollController` pada `NotesList`.
- **Network Caching & Retry (`Dio`):** Mengonfigurasi timeout (`connectTimeout` 10s, `receiveTimeout` 15s), header `Accept-Encoding: gzip, deflate`, `_GetCacheInterceptor` (TTL 60 detik), serta retry otomatis hingga 2 kali untuk error sementara pada request `GET`.

---

## 🛠️ Langkah-Langkah Praktikum

1. **Baseline Profiling & Audit (`docs/performance-findings.md`):**
   - Menjalankan aplikasi dan merekam metrik frame di Flutter DevTools (`screenshots/before-profile.png`).
   - Mengaudit kode di `lib/` dan mengidentifikasi bottleneck rebuild, isolasi paint, caching SQLite, dan konfigurasi `Dio`.
2. **Optimasi UI & State (`lib/features/chat/`, `lib/features/auth/`):**
   - Menerapkan `.select()` pada `chatProvider` dan `authStateProvider`.
   - Mengekstrak widget item dan membungkus area animasi/item dengan `RepaintBoundary`.
3. **Optimasi Data & Jaringan (`lib/features/notes/`, `lib/data/api_client.dart`):**
   - Menambahkan in-memory cache + pagination pada `NoteRepositoryImpl` dan `NotesList`.
   - Menambahkan `_GetCacheInterceptor` dan retry interceptor pada `buildApiClient`.
4. **Verifikasi & Laporan (`docs/performance-report.md`):**
   - Melakukan profiling ulang pada skenario yang sama (`screenshots/after-profile.png`) dan membandingkan hasilnya.

---

## 📸 Dokumentasi Tangkapan Layar (Screenshots)

### 1. Sebelum Optimasi (*Before*)
Terlihat 15 frame melewati batas 17 ms (60 FPS) dengan spike hingga ~27–33 ms pada UI & Raster Thread:

![Before Profiling](screenshots/before-profile.png)

### 2. Sesudah Optimasi (*After*)
Jumlah slow frame turun drastis menjadi hanya 1 frame di batas ~17 ms (Raster Thread), dengan seluruh UI Thread frame stabil di bawah ~12 ms:

![After Profiling](screenshots/after-profile.png)

---

## 🧪 Hasil Pengujian & Analisis

Verifikasi akhir dijalankan pada folder `11-week-11-performance-optimization/`:
- `flutter analyze`: **No issues found!**
- `flutter test`: **All tests passed!** (27/27 unit & widget tests lulus)

Laporan lengkap metrik dan refleksi tersedia di [docs/performance-report.md](docs/performance-report.md).
