# Umbrella PRD: EduQuest Engine — Jelajah Nusantara

## 1. Product Vision & Philosophy
EduQuest Engine adalah *reusable, content-driven educational game engine* berbasis Flutter yang dirancang untuk merilis berbagai game trivia/edukasi tanpa menulis ulang *core logic*. 

Prinsip fundamental engine:
> **"Build the engine once. Create the content many times."**

Produk pertama dari engine ini adalah **Jelajah Nusantara — Kuis Sejarah Indonesia**, namun seluruh sistem (Lesson, Quiz, Gamifikasi, Storage) bersifat agnostik terhadap topik pembelajaran. Engine tidak boleh memiliki logic spesifik subjek (seperti `if (game == "history")`).

---

## 2. Keputusan Final User: Versi 1 (V1) Tanpa Iklan

> [!IMPORTANT]
> **KEPUTUSAN FINAL PEMILIK PRODUK:**
> **Versi 1 (V1) dirilis 100% TANPA IKLAN (`adsEnabled: false`)**. Seluruh integrasi Google Mobile Ads SDK (AdMob), penayangan iklan rewarded/interstitial, konfigurasi native AdMob App ID, dan Ad Units ditunda sepenuhnya ke **Versi 2 (V2)**.
> - Tidak ada panggilan inisialisasi, pemuatan, atau penayangan iklan pada build V1.
> - Tidak ada ketergantungan iklan untuk sistem nyawa, hint, atau perolehan reward.
> - Mekanisme isi ulang nyawa di V1 murni mengandalkan regenerasi waktu dan penukaran Koin virtual.

---

## 3. Target Audience & Analisis Regulasi Privasi Anak (COPPA / Families)

### Target User
- **Audiens Utama:** Pelajar SMP/SMA, Mahasiswa, dan penggemar trivia sejarah/budaya.
- **Rentang Usia Desain:** 12+ tahun (berdasarkan konep.md Bab 3).

### Regulasi Privasi & Kebijakan Google Play (Tanpa Iklan di V1)
1. **Perlindungan Privasi Anak & Bebas Pelacak (COPPA / GDPR-K):**
   - Mengingat audiens mencakup usia 12+ dan berpotensi menarik minat keluarga/anak, ketiadaan SDK iklan pada V1 memberikan keunggulan privasi mutlak.
   - Aplikasi beroperasi 100% lokal (*offline-first*): DILARANG mengumpulkan identifier pribadi (PII), nomor telepon, atau data lokasi. Tidak ada transmisi analitik pihak ketiga keluar perangkat.
2. **Kesiapan Rencana Iklan V2 (Kategori Families):**
   - Ketika iklan diaktifkan pada V2, SDK wajib memenuhi syarat Google Play Families Policy (hanya SDK bersertifikasi keluarga dan menyertakan flag `tagForChildDirectedTreatment(true)`).
3. **Risiko Repetitive Content & Templating:**
   - Kebijakan Google Play melarang kloning aplikasi massal tanpa diferensiasi nilai.
   - **Mitigasi:** Engine mendukung pembedaan visual menyeluruh (*theming* warna, maskot, tipografi), interaksi materi khusus per topik pembelajaran, dan narasi berkualitas tinggi.

---

## 4. Scope & Batasan Engine (V1 vs V2 Roadmap)

### In-Scope Versi 1 (Engine Core V1 - 100% Offline & Ad-Free)
- **Content-Driven Core Loop:** Splash -> Onboarding -> Home -> Chapter & Level Navigation -> Lesson -> Quiz (MCQ & True/False) -> Result -> Gamification Rewards.
- **Offline-First Persistence:** Seluruh materi (*Lesson*) dan kuis (*Quiz*) tersimpan lokal di dalam aplikasi via JSON dan SQLite (Drift).
- **Aksesibilitas Belajar Mutlak:** **Materi pembelajaran (Lesson) HARUS SELALU dapat diakses gratis tanpa pengurangan nyawa (Lives), tanpa iklan, dan tanpa koneksi internet.**
- **Gamifikasi Tanpa Iklan:** Sistem XP, Player Level, Saldo Koin virtual, Sistem Nyawa (regenerasi waktu + isi koin), Daily Streak, Pencapaian (Achievements), dan Daily Challenge.
- **Flavor & Modular Architecture:** Multi-product flavor support untuk menghasilkan bundle aplikasi independen.

### Out-of-Scope Versi 1 (Ditunda ke Versi 2 / Masa Depan)
- **Monetisasi Iklan (V2 Roadmap):** Google Mobile Ads SDK, Rewarded Ads (+1 Nyawa / Double Coins), Interstitial Ads, dan Ad Units Config.
- Realtime multi-player / PvP.
- Implementasi Web Admin / Laravel CMS (Fase 3).
- In-App Purchase (IAP) uang riil.
- Gameplay interaktif kompleks di luar Q&A (misal drag-and-drop syntax compiler atau cooking interactive mini-game). Fitur interaktif non-kuis membutuhkan modul kode baru, bukan hanya JSON.

---

## 5. Requested MVP vs Proposed Staging

Berdasarkan *konep.md* (Bab 45 & 46), scope MVP yang diminta mencakup 13 layar (termasuk Profile, Achievement, Daily Challenge). Tahapan implementasi teknis diselaraskan dengan keputusan V1 Tanpa Iklan:

```mermaid
flowchart LR
    Fase1["Fase 1: Core Engine Proof\n(10 Level, Lesson, Quiz, Result, Drift - No Ads)"] --> Fase2["Fase 2: Gamifikasi & Profile V1\n(Lives non-ads, Streak, Achievement, Profile - No Ads)"]
    Fase2 --> FaseV2["Fase V2 (Roadmap):\nMonetisasi AdMob & Multi-Flavor Expansion"]
```

- **Fase 1 (Core Gameplay & Data Integrity V1):** Engine lesson, generic quiz parser, result ledger atomik, navigasi go_router, dan database SQLite lokal. Bebas iklan.
- **Fase 2 (Full Gamification & Profile V1 - Requested MVP Release):** Menuntaskan Profile screen (sesuai requested MVP Bab 46), Achievement, Streak, Daily Challenge, dan Lives (regenerasi waktu & koin). Bebas iklan.
- **Fase V2 Roadmap (Monetisasi & Lanjutan):** Integrasi AdMob SDK (Rewarded & Interstitial), manifest placeholder AdMob, dan Content Pack kedua (*Cooking/Coding*).

---

## 6. Review Konten & Integritas Lisensi Hak Cipta
- Jika materi sejarah atau bank soal dibuat dengan bantuan AI:
  - **Wajib Human Editorial Review:** Setiap fakta sejarah, tahun, nama tokoh, dan narasi wajib diverifikasi oleh kurator manusia untuk mencegah halusinasi sejarah.
  - **Audit Lisensi Hak Cipta Aset:** Seluruh ilustrasi pahlawan, candi, peta, dan audio wajib memiliki lisensi bebas royalti (Public Domain, Creative Commons, atau original). Atribusi dicantumkan di layar Pengaturan.

---

## 7. Keputusan Terbuka (Open Decisions & Proposed Recommendations)

> [!IMPORTANT]
> Seluruh poin di bawah ini berstatus **USULAN ARSITEKTUR (PROPOSED)** dan belum disahkan sebagai keputusan final oleh pemilik produk (*Carry-Forward Validation*).

1. **Passing / Unlock Threshold:**
   - *Pertanyaan:* Apakah level terbuka jika pemain mencapai skor 100%, atau cukup threshold minimal (misal 70% atau 2 dari 3 soal)?
   - *Usulan:* Tentukan threshold persentase atau jumlah benar. Persentase 70% bukan ekuivalen 2 dari 3: pada level 3 soal, 70% memerlukan 3 benar. Keputusan tetap menunggu user.
2. **Reward Replay:**
   - *Pertanyaan:* Apakah pemain yang memainkan ulang level yang sudah tamat tetap mendapatkan Koin dan XP?
   - *Usulan:* XP penuh hanya diberikan pada status `first_clear`. Pada *replay*, berikan bonus XP kecil (misal 20%) dan 0 Koin untuk mencegah *grinding exploit*.
3. **Life Regeneration & Offline Device-Clock Limitation:**
   - *Pertanyaan:* Bagaimana memvalidasi regenerasi nyawa (misal +1 nyawa / 20 menit) saat offline tanpa eksploitasi jam HP?
   - *Batasan Nyata:* Monotonic clock Android (`elapsedRealtime`) ter-reset saat reboot. Tanpa server, proteksi offline murni mengandalkan deteksi heuristik perbandingan `last_known_wall_clock`. Jika waktu berjalan mundur (*time rollback*), timer dibekukan sementara.
4. **Streak Claim Idempotency & Timezone:**
   - *Pertanyaan:* Bagaimana mendefinisikan batas hari streak saat timezone berpindah?
   - *Usulan:* Gunakan tanggal kalender lokal pemain (`YYYY-MM-DD`). Satu tanggal hanya bisa mencatat satu transaksi streak di `reward_ledger`.
5. **Skip / Hint Semantics:**
   - *Pertanyaan:* Berapa biaya koin untuk Hint dan Skip?
   - *Usulan:* Hint 20 Koin (menghapus 2 opsi salah 50:50). Skip 50 Koin (menyelesaikan soal tanpa penalti nyawa).
