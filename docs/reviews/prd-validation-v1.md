# Review & Validasi PRD: EduQuest Engine Versi 1 (V1 No Ads)

## 1. Ringkasan Eksekutif & Verdict
- **Verdict Kelayakan:** **FEASIBLE (LAYAK DIKEMBANGKAN)**.
- **Status Kontrak:** Layak sebagai dasar implementasi; keputusan gameplay pada bagian 4 belum final. Validasi ini memeriksa dokumen, bukan membuktikan aplikasi berjalan.
- **Keputusan Final User:** **Versi 1 (V1) RILIS TANPA IKLAN**. Seluruh integrasi SDK periklanan (AdMob), penayangan iklan rewarded/interstitial, konfigurasi Ad Unit, dan izin terkait ditunda sepenuhnya ke **Versi 2 (V2)**.

---

## 2. Keputusan Final User & Rekonsiliasi Ruang Lingkup V1

1. **`adsEnabled = false` pada Master Config:**
   - Berkas `game_config.json` pada build V1 menetapkan `"adsEnabled": false`.
   - Core engine V1 **TIDAK** mengintegrasikan library `google_mobile_ads` pada `pubspec.yaml`, tidak memanggil fungsi inisialisasi SDK, dan tidak memuat berkas konfigurasi iklan (`ads.json`).
2. **Nol Ketergantungan Iklan untuk Gameplay & Progres:**
   - **Sistem Nyawa (Lives):** V1 tidak memakai iklan. Regenerasi waktu dan penukaran Koin menjadi opsi non-ads; interval 20 menit dan harga refill masih usulan. CTA iklan dihapus dari spesifikasi V1, bukan dari aplikasi yang telah diimplementasikan.
   - **Sistem Hadiah (Result):** Tidak ada opsi penggandaan reward "2x Coins via Ads".
   - **Akses Materi Belajar (Lesson):** Menegaskan kembali prinsip edukasi: materi pelajaran tetap 100% gratis, bebas hambatan, tanpa nyawa, dan tanpa iklan.
3. **Penyederhanaan Build Native V1:**
   - `AndroidManifest.xml` pada build V1 **TIDAK MEMERLUKAN** placeholder `com.google.android.gms.ads.APPLICATION_ID`.
   - Tidak memerlukan *Consent Management Platform* (CMP/UMP) untuk privasi iklan di V1.
4. **Privasi & Regulasi Anak Tetap Relevan:**
   - Meskipun tanpa iklan, kepatuhan terhadap audiens usia 12+ dan kategori *Families* (COPPA / GDPR-K) tetap dijaga: V1 beroperasi 100% lokal tanpa mengumpulkan identifier pribadi (PII), tanpa pelacak analitik pihak ketiga, dan tanpa transmisi data keluar perangkat.

---

## 3. Rekonsiliasi Kontradiksi Konkret yang Diperbaiki

| Komponen Dokumen | Kontradiksi Lama | Perbaikan Terverifikasi (V1 No Ads & Konsistensi Engine) |
|---|---|---|
| **Fitur Ads (`docs/features/ads/prd.md`)** | Menguraikan implementasi AdMob aktif di V1. | Status diubah menjadi **V2 ROADMAP (DITUNDA)**. V1 menetapkan `adsEnabled: false` dan nol ketergantungan SDK. |
| **Sistem Nyawa (`docs/features/lives/prd.md`)** | Menyediakan opsi CTA "Tonton Iklan (+1 Nyawa)". | Opsi iklan dihapus dari flow V1. Refill hanya mengandalkan waktu dan Koin virtual (atau mekanisme non-ads yang disetujui). |
| **Layar Hasil (`docs/features/result/prd.md`)** | Referensi potensi bonus koin via iklan. | Dihapus; perolehan reward murni deterministik berdasarkan performa kuis. |
| **Layar Home & Lesson** | Mention dialog tonton iklan saat nyawa 0. | Teks diperbaiki: hanya menampilkan info regenerasi waktu atau isi ulang via Koin. |
| **Penanganan Soal Tak Dikenali (`quiz` & `architecture`)** | Menghapus atau melewati soal secara diam-diam (*silent skip*). | **Dipertahankan dari parent review:** Menandai level yang terdampak sebagai **tidak kompatibel / terkunci (*block affected level*)** dan menampilkan pesan butuh pembaruan. Dilarang melewati soal diam-diam karena mengubah denominator skor, kelulusan, dan reward. |
| **Idempotensi Reward (`reward_ledger`)** | Boolean sederhana per level atau timestamp baru. | **Dipertahankan dari parent review:** Menggunakan format key sesi persisten `{game_id}:{persisted_session_id}:{reward_kind}` yang dibangkitkan sebelum sesi kuis dimulai. Stabil saat retry. |
| **Evaluasi Kuis vs UI** | Logika evaluasi bercampur di UI handler. | **Dipertahankan dari parent review:** Evaluasi jawaban dan kalkulasi skor berada di layer domain (Pure Dart); Handler UI murni bertanggung jawab merender komponen tampilan. |
| **Catatan Desain Mockup** | Prompt/mockup sebelumnya memuat teks tombol tonton iklan. | Mockup aktual yang sudah ter-generate dipertahankan (tanpa klaim palsu bahwa gambar telah berubah), namun manifest mencatat catatan desain revisi V1 (no ads CTA). |

---

## 4. Blocker Keputusan Tersisa (Open Decisions Status)

Seluruh poin berikut tetap berstatus **USULAN ARSITEKTUR (PROPOSED)** dan belum disahkan secara sepihak sebagai persetujuan user:
1. **Passing / Unlock Threshold:** Belum diputuskan. Threshold 70% memerlukan 3 jawaban benar pada level berisi 3 soal; 2 dari 3 hanya 66,67%. Pilih persentase atau jumlah benar secara eksplisit, jangan menyamakannya.
2. **Reward Replay:** Usulan tetap memberikan 20% bonus XP dan 0 Koin untuk permainan ulang level tamat guna mencegah grinding eksploitatif.
3. **Game Over & Device Clock Limitations:** Diakui secara terbuka bahwa monotonic clock Android (`elapsedRealtime`) tidak bertahan melintasi reboot perangkat. Mitigasi offline mengandalkan heuristik perbandingan `last_known_wall_clock`.
4. **Timezone Shift & Daily Streak:** Usulan evaluasi tanggal berbasis kalender lokal perangkat (`YYYY-MM-DD`) dengan toleransi pergantian hari pada pukul 00:00 lokal.
5. **Biaya Virtual Hint / Skip:** Usulan 20 Koin untuk Hint (50:50) dan 50 Koin untuk Skip tanpa penalti nyawa.

---

## 5. Acceptance Tests Khusus V1 (No Ads Verification)

### Skenario 1: Verifikasi Nol Inisialisasi SDK Iklan & Nol Network Request
- **Given** aplikasi V1 dikompilasi dengan konfigurasi `game_config.json` (`"adsEnabled": false`).
- **When** aplikasi dijalankan dari keadaan *cold boot*.
- **Then** `AppBootstrap` tidak memuat modul iklan, tidak ada panggilan ke AdMob SDK, dan monitor jaringan mencatat nol traffic HTTP/HTTPS terkait iklan.

### Skenario 2: Modal Nyawa Habis pada V1 Tanpa CTA Iklan
- **Given** pemain kehabisan nyawa (`currentLives == 0`) saat mengerjakan kuis.
- **When** modal pop-up "Nyawa Habis" muncul di layar.
- **Then** modal HANYA menyajikan sisa waktu regenerasi nyawa dan tombol "Gunakan Koin", serta TIDAK MENAMPILKAN tombol atau tawaran "Tonton Iklan".

### Skenario 3: Pengerjaan Kuis Offline Sepenuhnya Berjalan Normal
- **Given** perangkat dalam mode pesawat (*airplane mode* / offline) dan `adsEnabled == false`.
- **When** pemain membaca lesson, menjawab 3 soal kuis benar, dan mencapai layar Result.
- **Then** seluruh alur berjalan mulus tanpa peringatan jaringan, perolehan XP/Koin tercatat ke `reward_ledger`, dan level berikutnya terbuka secara atomik di SQLite.
