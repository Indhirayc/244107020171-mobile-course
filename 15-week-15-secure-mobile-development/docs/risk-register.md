# Risk Register — Campus Notify (Week 15)

Daftar risiko keamanan yang teridentifikasi pada aplikasi **Campus Notify** beserta status mitigasinya.

| ID | Aset / Area | Kategori OWASP | Tingkat Risiko Awal | Status Mitigasi |
|---|---|---|---|---|
| R-01 | Pengiriman Gemini API Key | M1 | Tinggi | Belum diterapkan (Tahap Hardening) |
| R-02 | Konfigurasi `AndroidManifest.xml` & Cleartext | M5, M6, M8 | Sedang | Belum diterapkan (Tahap Hardening) |
| R-03 | Isolasi `TokenStore.clear()` (`deleteAll`) | M6, M9 | Sedang | Belum diterapkan (Tahap Hardening) |
| R-04 | Logging `debugPrint` pada Build Non-Debug | M6 | Sedang | Belum diterapkan (Tahap Hardening) |
| R-05 | Binary Protection / Minification Release | M7 | Sedang | Belum diterapkan (Tahap Hardening) |
