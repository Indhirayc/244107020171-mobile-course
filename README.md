# 244107020171 — Mobile Course Portfolio

**Nama:** Indhira Yuantika Christy
**NIM:** 244107020171
**Mata Kuliah:** Pemrograman Mobile

---

## 📱 Deskripsi

Repository ini berisi dokumentasi dan hasil praktikum mata kuliah **Pemrograman Mobile** selama satu semester.

Setiap minggu berisi materi pembelajaran, implementasi aplikasi, eksperimen, dokumentasi, serta hasil pembelajaran yang telah dikerjakan.

Portfolio ini digunakan untuk mendokumentasikan proses belajar mulai dari dasar **Flutter & Dart**, pengembangan aplikasi mobile, integrasi API, penyimpanan lokal, keamanan, hingga deployment dan final project.

---

## 📂 Struktur Portfolio

```text
244107020171-mobile-course/
│
├── README.md
│
├── 01-week-1-mobile-development-ecosystem-flutter-refresh/
├── 02-week-2-declarative-ui-responsive-design/
├── 03-week-3-navigation-state-management/
├── 04-week-4-networking-rest-api/
├── 05-week-5-local-storage-offline-first/
├── 06-week-6-authentication-security-fcm/
├── 07-week-7-clean-architecture/
├── 08-week-8-mid-project-review-code-review/
├── 09-week-9-ai-assisted-development/
├── 10-week-10-ai-feature-integration/
├── 11-week-11-performance-optimization/
├── 12-week-12-testing-quality-assurance/
├── 13-week-13-ci-cd-automation/
├── 14-week-14-deployment-monitoring/
├── 15-week-15-secure-mobile-development/
├── 16-week-16-final-project-expo/
│
├── notes/
└── portfolio-summary.md
```

---

## 🛠️ Teknologi

Teknologi dan tools yang digunakan dalam pembelajaran:

* **Flutter** — Framework pengembangan aplikasi mobile
* **Dart** — Bahasa pemrograman utama
* **Riverpod** — State management
* **GoRouter** — Navigasi dan routing
* **Dio** — HTTP client untuk REST API
* **JSONPlaceholder** — Dummy REST API untuk praktikum
* **SharedPreferences** — Penyimpanan key-value untuk preferensi lokal
* **sqflite (SQLite)** — Database lokal untuk penyimpanan data terstruktur dan offline
* **Android Studio** — Android development environment
* **Android SDK** — Tools dan platform Android
* **Visual Studio Code** — Code editor
* **Git** — Version control
* **GitHub** — Repository dan dokumentasi project
* **Firebase Cloud Messaging (FCM)** — Push notification dan topic messaging
* **flutter_local_notifications** — Menampilkan notifikasi lokal
* **flutter_secure_storage** — Penyimpanan token autentikasi secara aman
* **GitHub Copilot** — AI-assisted development dan refactoring
* **Flutter Test & Integration Test** — Unit testing, widget testing, dan integration testing
* **Flutter DevTools** — Profiling performa CPU/frame dan memori
* **GitHub Actions** — CI/CD automation untuk format, analisis, test, dan build Android
* **Firebase App Distribution, Crashlytics & Analytics** — Distribusi beta privat, pelaporan error, dan telemetry non-sensitif

---

## 📊 Progress Pembelajaran

| Minggu | Materi                                         |   Status  |
| :----: | ---------------------------------------------- | :-------: |
|   01   | Mobile Development Ecosystem & Flutter Refresh | ✅ Selesai |
|   02   | Declarative UI & Responsive Design             | ✅ Selesai |
|   03   | Navigation & State Management                  | ✅ Selesai |
|   04   | Networking & REST API                          | ✅ Selesai |
|   05   | Local Storage & Offline First                  | ✅ Selesai |
|   06   | Authentication, Security & FCM                 | ✅ Selesai |
|   07   | Clean Architecture                             | ✅ Selesai |
|   08   | Mid Project Review & Code Review               | ✅ Selesai |
|   09   | AI-assisted Development / Vibe Coding          | ✅ Selesai |
|   10   | AI Feature Integration                         | ✅ Selesai |
|   11   | Performance Optimization                       | ✅ Selesai |
|   12   | Testing & Quality Assurance                    | ✅ Selesai |
|   13   | CI/CD & Automation                             | ✅ Selesai |
|   14   | Deployment & Monitoring                        | ✅ Selesai |
|   15   | Secure Mobile Development                      | ✅ Selesai |
|   16   | Final Project Expo                             |  ⏳ Belum  |

---

## 📚 Materi yang Sudah Dipelajari

### Week 01 — Mobile Development Ecosystem & Flutter Refresh

Mempelajari dasar ekosistem pengembangan aplikasi mobile dan melakukan refresh terhadap Flutter, termasuk struktur project, widget dasar, serta penggunaan Flutter untuk membangun aplikasi mobile.

**Status:** ✅ Selesai

### Week 02 — Declarative UI & Responsive Design

Mempelajari konsep **declarative UI** pada Flutter serta penerapan layout yang responsif menggunakan berbagai widget dan teknik layout.

**Status:** ✅ Selesai

### Week 03 — Navigation & State Management

Mempelajari navigasi antar halaman menggunakan **GoRouter** serta pengelolaan state menggunakan **Riverpod**. Praktikum mencakup navigasi multi-page, aplikasi ToDo, penggunaan Provider dan AsyncNotifier, serta penanganan state loading, error, dan success menggunakan AsyncValue.

**Status:** ✅ Selesai

### Week 04 — Networking & REST API

Mempelajari integrasi aplikasi Flutter dengan **REST API** menggunakan Dio, penerapan repository pattern, model JSON yang aman terhadap null, serta state management menggunakan Riverpod.

Praktikum juga mencakup error handling, pagination dan infinite scroll, penggunaan GoRouter untuk halaman detail post, refactoring komponen, serta unit testing menggunakan fake repository tanpa melakukan HTTP request secara langsung.

**Status:** ✅ Selesai

### Week 05 — Local Storage & Offline First

Mempelajari penyimpanan data lokal pada Flutter menggunakan **SharedPreferences** untuk preferensi sederhana dan **SQLite (sqflite)** untuk penyimpanan data terstruktur secara persisten.

Praktikum mencakup penerapan repository pattern, Riverpod, cache-first untuk data API, dirty flag dan proses sinkronisasi catatan, simulasi kondisi offline, serta penyimpanan cache agar data tetap dapat diakses tanpa koneksi internet.

Selain itu, dilakukan refactoring dengan memisahkan widget `NoteTile` dan logika sinkronisasi, menambahkan halaman detail catatan menggunakan **GoRouter**, serta melakukan unit testing menggunakan fake repository tanpa bergantung pada database SQLite sungguhan.

**Status:** ✅ Selesai

### Week 06 — Authentication, Security & FCM

Mempelajari implementasi **autentikasi dan keamanan aplikasi Flutter**, meliputi login, penyimpanan token menggunakan **flutter_secure_storage**, pengelolaan sesi pengguna, refresh token otomatis menggunakan **Dio Interceptor**, serta proteksi halaman menggunakan **GoRouter** dan **Riverpod**.

Praktikum juga mencakup integrasi **Firebase Cloud Messaging (FCM)** untuk mengelola izin notifikasi, token lifecycle (`getToken` dan `onTokenRefresh`), penerimaan notifikasi pada kondisi **foreground, background, dan terminated**, navigasi melalui deep link, serta pengelolaan topic messaging menggunakan `subscribeToTopic()` dan `unsubscribeFromTopic()`.

Selain itu, dilakukan **AI Challenge menggunakan GitHub Copilot**, refactoring struktur kode, pemisahan konstanta route dan penanganan error API, serta unit testing dan widget testing. Pengujian terakhir menunjukkan **11 test berhasil dijalankan**, termasuk smoke test yang mengisolasi inisialisasi Firebase Messaging.

Integrasi backend untuk registrasi token perangkat masih menggunakan konfigurasi contoh dan belum diverifikasi dengan server produksi.

**Status:** ✅ Selesai

### Week 07 — Clean Architecture

Mempelajari penerapan **Clean Architecture** pada Flutter menggunakan pendekatan **feature-first**, pemisahan **Presentation, Domain, dan Data Layer**, serta prinsip SOLID dan dependency rule.

Praktikum mencakup audit arsitektur, implementasi repository pattern, use case, dependency injection menggunakan Riverpod, serta refactoring fitur **Notes dan Auth**.

Selain itu, dilakukan **AI Challenge menggunakan ChatGPT** untuk mengevaluasi rancangan arsitektur dan menghindari over-engineering, serta unit testing menggunakan fake repository.

Hasil pengujian menunjukkan **`flutter analyze` tanpa masalah** dan **16 test berhasil dijalankan**.

**Status:** ✅ Selesai

---

### Week 08 — Mid Project Review & Code Review

Mempelajari proses code review dan evaluasi kualitas pengembangan aplikasi Flutter melalui penerapan Conventional Commits, pengelolaan branch, Pull Request, serta prinsip review kode yang bertanggung jawab.

Praktikum mencakup audit riwayat Git, pengembangan fitur validasi judul catatan, penerapan Clean Architecture melalui Use Case AddNote, self-review terhadap PR #1, serta evaluasi ukuran Pull Request. Selain itu, dilakukan konfigurasi GitHub Actions untuk mengotomatisasi pemeriksaan Dart Formatter, flutter analyze, dan flutter test.

Selanjutnya, dilakukan AI Challenge menggunakan GitHub Copilot untuk mengidentifikasi potensi masalah kode, memverifikasi rekomendasi AI, serta mendokumentasikan keputusan penerimaan dan penolakan temuan. Kegiatan juga mencakup refactoring, pengujian otomatis, pengujian manual, dan dokumentasi refleksi code review.

Hasil pengujian menunjukkan flutter analyze tanpa masalah, 33 file telah sesuai format Dart, dan 20 test berhasil dijalankan.

Status: ✅ Selesai

---

### Week 09 — AI-assisted Development / Vibe Coding

Mempelajari workflow *AI-assisted development* (`prompt`, `generate`, `verify`, `test`, `refactor`, `explain`) untuk meningkatkan produktivitas pengembangan aplikasi Flutter secara bertanggung jawab dan terukur.

Praktikum mencakup penerapan Formula 5 Slot dalam prompt engineering untuk menambahkan fitur pencarian judul catatan (*Search Notes*) dan penanganan *Empty State* pada basis aplikasi Offline Notes. Selain itu, dilakukan evaluasi kritis dan deteksi halusinasi kode AI (koreksi package usang Riverpod `StateProvider` ke `NotifierProvider`, perbaikan lifecycle `ConsumerState.build`), refactoring arsitektur, serta pencatatan log lengkap pada `docs/ai-log.md`.

Hasil pengujian menunjukkan `flutter analyze` bersih tanpa issue, formatting Dart rapi, dan 8 unit test berhasil dijalankan (100% passed).

Status: ✅ Selesai

---

### Week 10 — AI Feature Integration

Mempelajari integrasi model kecerdasan buatan (*Large Language Model / LLM API*) ke dalam aplikasi mobile Flutter secara aman, terstruktur, dan efisien.

Praktikum mencakup perancangan antarmuka obrolan (*Chat Interface*) asisten kampus interaktif dengan *streaming/loading indicator*, implementasi *AI Service Layer* terisolasi yang mengonsumsi Google Gemini 1.5 Flash REST API, manajemen kredensial aman menggunakan `flutter_secure_storage` (Android Keystore / iOS Keychain) tanpa pernah meng-hardcode API key pada repositori, serta manajemen state percakapan menggunakan Riverpod `Notifier`.

Selain itu, dilakukan perancangan prompt sistem dan batasan privasi (*guardrails*), mitigasi risiko kebocoran data sensitif dan lonjakan biaya, penanganan error kuota (`HTTP 429`) dengan dialog *fallback* yang anggun (*graceful degradation*) menuju catatan offline lokal, serta dokumentasi log interaksi lengkap pada `docs/ai-log.md`.

Hasil pengujian menunjukkan `flutter analyze` bersih tanpa issue (0 warnings) dan 27 unit test berhasil dijalankan dengan predikat hijau (100% passed).

Status: ✅ Selesai

---

### Week 11 — Performance Optimization

Mempelajari profiling dan optimasi performa aplikasi Flutter pada UI Thread, Raster Thread, memori, dan jaringan menggunakan **Flutter DevTools** pada proyek [11-week-11-performance-optimization](11-week-11-performance-optimization/README.md).

Praktikum mencakup audit kode dan baseline profiling sebelum optimasi, pengurangan *widget rebuild* berlebih dengan **Riverpod `.select()`** dan isolasi `Consumer` pada `ChatScreen` serta `LoginPage`, ekstraksi item widget (`_ChatMessageBubble`, `_ChatInputBar`, `_TypingIndicator`, `_NoteTile`) dengan `ValueKey` dan **`RepaintBoundary`**, penerapan *in-memory TTL cache* (30 detik) dan *lazy batching* 20 item pada `NoteRepositoryImpl` serta `NotesList`, serta penambahan `_GetCacheInterceptor` (TTL 60 detik) dan retry error sementara pada `Dio` (`api_client.dart`).

Hasil evaluasi pada [docs/performance-report.md](11-week-11-performance-optimization/docs/performance-report.md) menunjukkan penurunan *slow frame* (>17 ms) pada jendela grafik DevTools dari 15 dari 36 frame (spike hingga ~33 ms) menjadi 1 dari 16 frame dengan seluruh frame UI Thread stabil di bawah ~12 ms, serta `flutter analyze` bersih (`No issues found!`) dan **27/27 test** lulus.

**Status:** ✅ Selesai

---

### Week 12 — Testing & Quality Assurance

Mempelajari strategi pengujian otomatis pada aplikasi Flutter meliputi **Unit Test**, **Widget Test**, dan **Integration Test**, pemisahan dependensi menggunakan *fake repository*, serta evaluasi cakupan kode (`flutter test --coverage`) pada proyek [12-week-12-testing-quality-assurance](12-week-12-testing-quality-assurance/README.md).

Praktikum mencakup penambahan helper validasi `isValidNoteTitle()` dan `Key` stabil pada `NotesPage`, pengujian unit dan kasus tepi menggunakan `FakeNoteRepository` (`test/notes_validation_and_fake_test.dart`), pengujian UI dan interaksi pengguna (`test/notes_page_widget_test.dart`), serta pengujian alur *end-to-end* (`integration_test/app_test.dart`). Pengujian widget berhasil menangkap dan memperbaiki bug nyata pada lifecycle `TextEditingController.dispose()` serta overflow `AlertDialog` melalui ekstraksi `_AddNoteDialog`.

Hasil pengujian menunjukkan `flutter analyze` bersih (`No issues found!`), **34/34 unit & widget test lulus** dengan cakupan kode **320 / 904 baris (35.4%)**, serta pencatatan kendala eksekusi `integration_test` pada target `windows` karena belum tersedianya Visual Studio C++ toolchain.

**Status:** ✅ Selesai

---

### Week 13 — CI/CD & Automation

Mempelajari otomatisasi pipeline **CI/CD** dari commit/pull request hingga menghasilkan artefak build Android menggunakan **GitHub Actions**, penerapan *semantic versioning*, dan keamanan penyimpanan *secrets* pada proyek [13-week-13-ci-cd-automation](13-week-13-ci-cd-automation/README.md).

Praktikum mencakup penyiapan versi `1.1.0+2` pada `pubspec.yaml`, pembuatan workflow [.github/workflows/flutter-ci.yml](.github/workflows/flutter-ci.yml) dengan hak akses minimum (`contents: read`) dan `concurrency`, otomatisasi `flutter pub get`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos`, `flutter test --coverage`, `flutter build apk --release`, `flutter build appbundle --release`, serta unggah artefak `android-builds` (`app-release.apk` dan `app-release.aab`) selama 7 hari. Dilakukan juga pembaruan Android Gradle Plugin `9.1.1` dan Gradle `9.5.0` agar build rilis berjalan di runner CI.

Hasil verifikasi lokal menunjukkan format bersih (`0` perubahan), `flutter analyze --fatal-infos` tanpa masalah, **34/34 test lulus**, serta eksekusi GitHub Actions **Flutter CI** (`#2`, commit `465c743`) berstatus **Success** dengan **1 artifact** (`android-builds`).

**Status:** ✅ Selesai

---

### Week 14 — Deployment & Monitoring

Mempelajari alur persiapan kandidat rilis, distribusi beta terbatas, serta integrasi monitoring crash dan analytics pada proyek [14-week-14-deployment-monitoring](14-week-14-deployment-monitoring/README.md).

Praktikum mencakup penambahan aturan ignore keystore (`*.jks`, `*.keystore`, `android/key.properties`) pada `.gitignore`, penyiapan kandidat beta `1.2.0+3` (`app-release.aab` **50.1 MB** dan `app-release.apk` **51.1 MB**) serta kandidat telemetry `1.2.0+4` (`app-release.apk` **51.8 MB**) menggunakan debug signing, distribusi beta melalui **Firebase App Distribution** (`campus-notify-7f567`, `Invited: 1`, `Accepted: 1`), serta instalasi dan pengujian fitur langsung pada perangkat Android (Login mock auth, Pengumuman, Debug FCM, dan Asisten AI Kampus).

Selain itu, telah diintegrasikan **Firebase Crashlytics** (`firebase_crashlytics: ^5.4.1`, plugin Gradle `3.0.3`, `FlutterError.onError`, `PlatformDispatcher.instance.onError`) dan **Firebase Analytics** (`firebase_analytics: ^12.6.1`, event non-sensitif `beta_feature_opened` pada `TelemetryService`, serta tombol uji aman di `DebugPage`). Pemeriksaan akhir menunjukkan `flutter analyze --fatal-infos` bersih (`No issues found!`) dan **34/34 test lulus**, namun **verifikasi penerimaan event Analytics DebugView dan laporan Crashlytics di Firebase Console belum terverifikasi** karena perangkat Android tidak terdeteksi oleh `adb devices`. Sesuai evaluasi pada [docs/release-report.md](14-week-14-deployment-monitoring/docs/release-report.md), perluasan distribusi ditahan pada lingkup privat terbatas.

**Status:** ✅ Selesai *(Implementasi & distribusi beta selesai; verifikasi dashboard Crashlytics & Analytics di Firebase Console belum terverifikasi)*

---

### Week 15 — Secure Mobile Development

Mempelajari audit keamanan, *threat modeling* menggunakan **STRIDE**, *security review* berbasis **OWASP Mobile Top 10 (2024)**, penyusunan *risk register*, serta implementasi *hardening* aplikasi mobile pada proyek [15-week-15-secure-mobile-development](15-week-15-secure-mobile-development/README.md).

Praktikum mencakup penyusunan [docs/threat-model.md](15-week-15-secure-mobile-development/docs/threat-model.md), [docs/security-review.md](15-week-15-secure-mobile-development/docs/security-review.md), dan [docs/risk-register.md](15-week-15-secure-mobile-development/docs/risk-register.md), diikuti penerapan *hardening*: memindahkan Gemini API key dari query URL ke HTTP header `x-goog-api-key` (`AiService`), mengisolasi `TokenStore.clear()` agar tidak menghapus `ai_api_key` saat logout, membatasi logging `debugPrint` melalui `logDebug()` (`kDebugMode`), menerapkan konfigurasi keamanan Android (`android:allowBackup="false"`, `android:usesCleartextTraffic="false"`, dan `network_security_config.xml`), serta mengaktifkan R8/minification dan *resource shrinking* pada release build (`app-release.apk` **51.8 MB**).

Hasil pengujian akhir menunjukkan `flutter analyze --fatal-infos` (**PASS**, `No issues found!`), `flutter test` (**35/35 PASS**), validasi XML (**PASS**), build debug APK (**PASS**), dan build release APK dengan R8 (**PASS**), sedangkan pengujian runtime pada perangkat fisik berstatus **NOT TESTED** karena perangkat Android belum terhubung di `adb devices`. Keterbatasan yang masih ada meliputi release signing masih memakai debug signing, autentikasi masih mock lokal, backend masih placeholder `example-campus-api.test`, API key di klien tetap berpotensi diekstrak bila perangkat dikompromikan, dan runtime APK release belum diuji.

**Status:** ✅ Selesai *(Hardening kode, konfigurasi, & build R8 selesai; pengujian runtime perangkat fisik belum dilakukan)*

---

## 📝 Dokumentasi

Setiap folder minggu berisi dokumentasi sesuai materi yang dipelajari, seperti:

* Source code
* Praktikum
* Eksperimen
* Screenshot hasil aplikasi
* Catatan pembelajaran
* README masing-masing minggu

---

## 🎯 Tujuan Portfolio

Portfolio ini dibuat untuk:

1. Mendokumentasikan proses pembelajaran Pemrograman Mobile.
2. Menyimpan hasil praktikum dan eksperimen selama satu semester.
3. Menunjukkan perkembangan kemampuan dalam menggunakan Flutter dan Dart.
4. Menjadi dokumentasi project yang dapat digunakan sebagai referensi di kemudian hari.

---

## 👤 Author

**Indhira Yuantika Christy**
**244107020171**

**D4 Teknik Informatika — Politeknik Negeri Malang**

---

> *Learning by building, experimenting, and improving.*
