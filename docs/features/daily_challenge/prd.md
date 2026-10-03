# PRD: Tantangan Harian (Daily Challenge)

## 1. Tujuan Fitur
Menyediakan variasi permainan harian yang segar dengan menyajikan 10 soal acak dari bank soal (*question bank*) yang diperbarui setiap hari pada pukul 00:00 waktu lokal. Memberikan hadiah ekstra besar (+100 XP dan +50 Koin) satu kali per hari untuk mendorong keterlibatan harian pemain.

## 2. User Flow Konkret
1. Pengguna membuka kartu "Tantangan Harian" pada layar Home.
2. Muncul dialog modal Tantangan Harian:
   - Menampilkan tanggal hari ini (misal: "Jumat, 2 Oktober 2026").
   - Status: "Tersedia" (jika belum dimainkan) atau "Selesai Hari Ini" (jika sudah tamat).
   - Rincian Misi: 10 Soal Trivia Acak.
   - Hadiah: +100 XP dan +50 Koin.
3. Pengguna menekan **"Mulai Tantangan"**:
   - Sistem membangkitkan daftar 10 soal menggunakan *deterministic daily seed* berbasis tanggal kalender offline.
   - Kuis berjalan menggunakan `QuizView` standar.
4. Pengguna menyelesaikan ke-10 soal:
   - Muncul layar hasil khusus tantangan harian.
   - Hadiah +100 XP dan +50 Koin ditambahkan secara atomik ke ledger.
   - Status tantangan hari tersebut ditandai selesai.

## 3. Aturan & Invariants
- **Invariant 1:** Hanya diperbolehkan satu kali klaim reward tantangan harian per tanggal kalender lokal (`idempotency_key: "daily_challenge_YYYY-MM-DD"`).
- **Invariant 2:** Soal yang di-generate bersifat deterministik per hari offline: menggunakan seed angka dari `hash(gameId + dateString)` sehingga urutan soal seragam tanpa memerlukan panggilan server backend.
- **Invariant 3:** **Tantangan Harian TIDAK MENGURANGI NYAWA regular pemain.** Pemain bebas menjawab tanpa takut kehabisan nyawa utama game.

## 4. Data Contract (Fields & Relasi Nyata)

### Drift SQLite Schema (`daily_challenge_record` table)
```sql
CREATE TABLE daily_challenge_record (
    date_key TEXT PRIMARY KEY,             -- Format: "YYYY-MM-DD"
    seed INTEGER NOT NULL,
    total_questions INTEGER NOT NULL DEFAULT 10,
    score INTEGER NOT NULL DEFAULT 0,
    is_completed BOOLEAN NOT NULL DEFAULT 0,
    reward_claimed BOOLEAN NOT NULL DEFAULT 0,
    completed_at INTEGER
);
```

## 5. Edge Cases
- **Jumlah bank soal di Content Pack kurang dari 10:** Algoritma generator mengambil seluruh soal yang ada tanpa duplikasi jika total bank soal < 10, atau mengulang soal jika diperlukan.
- **Pemain mulai bermain pukul 23:58 dan selesai pukul 00:05:** Validasi pencatatan reward merujuk pada `date_key` saat sesi tantangan diinisialisasi (hari kemarin) untuk mencegah kegagalan klaim.

## 6. Dependency
- `IContentRepository` (membaca seluruh bank soal `questions.json`).
- `IDailyChallengeRepository`, `IRewardLedgerRepository`.
- `go_router`.

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Menyelesaikan Tantangan Harian Pertama Kali
- **Given** tantangan harian untuk tanggal hari ini belum dikerjakan (`is_completed == false`).
- **When** pemain menyelesaikan 10 soal tantangan harian.
- **Then** saldo pemain bertambah 100 XP dan 50 Koin, transaksi dicatat di `reward_ledger`, dan status tanggal hari ini menjadi `is_completed = true`.

### Skenario 2: Mencegah Pengerjaan Ulang untuk Reward Ganda
- **Given** tantangan harian untuk hari ini telah berstatus `is_completed == true`.
- **When** pemain membuka kembali kartu Tantangan Harian di Home.
- **Then** tombol "Mulai Tantangan" dinonaktifkan dengan tulisan "Tantangan Hari Ini Selesai. Kembali lagi besok!".

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** 10 soal random setiap hari dengan reward +100 XP & +50 Koin.
- **Proposed Staging:**
  - *Fase 1 (MVP):* Seed deterministik offline lokal dan reward satu kali per hari.
  - *Future:* Papan peringkat skor harian (*Daily Leaderboard*).

## 9. Unresolved Decisions (Usulan Terbuka)
- **Batas Waktu Pengerjaan per Soal:** Apakah soal tantangan harian diberi timer (misal 15 detik per soal)? (*Usulan:* Tidak ada batas waktu di MVP agar tetap ramah santai bagi pelajar).
