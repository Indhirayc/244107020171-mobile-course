# Threat Model — Campus Notify (Week 15)

Dokumen ini merupakan kerangka awal *threat modeling* untuk aplikasi **Campus Notify** pada praktikum **Minggu 15: Secure Mobile Development**.

## 1. Ruang Lingkup & Aset Utama
- Gemini API Key (`ai_api_key` di `FlutterSecureStorage`)
- Sesi & Token Autentikasi (`TokenStore`)
- Data Catatan Lokal (`sqflite`)
- Komunikasi Jaringan & Deep Link (`Dio`, `http`, FCM)
- Binary Aplikasi Android (`APK`/`AAB`)

## 2. Identifikasi Ancaman & Kontrol Awal
- *Diisi dan diperbarui setelah implementasi hardening serta verifikasi pengujian.*
