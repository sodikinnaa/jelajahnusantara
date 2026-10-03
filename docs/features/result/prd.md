# PRD: Layar Hasil (Result) & Rewards (XP/Koin/Level)

## 1. Tujuan Fitur
Menyajikan rangkuman hasil evaluasi setelah seluruh soal dalam satu level diselesaikan. Menghitung persentase ketepatan jawaban, menentukan jumlah bintang (1–3 bintang), mengkalkulasi perolehan XP dan Koin, memicu efek naik level (*Level Up*), serta mengeksekusi transaksi penyimpanan reward secara atomik dan idempoten ke dalam SQLite `reward_ledger`.

## 2. User Flow Konkret
1. Pengguna menyelesaikan soal terakhir pada sesi kuis.
2. Router membuka rute `/result` dengan parameter ringkasan sesi (`QuizSessionResult`).
3. Layar Result menampilkan:
   - Animasi konfeti dan pemutaran SFX `level_complete.mp3`.
   - Perolehan Bintang:
     - 100% Benar: 3 Bintang Emas (Sempurna).
     - 67%–99% Benar: 2 Bintang.
     - 34%–66% Benar: 1 Bintang.
     - < 34% Benar: 0 Bintang (Gagal/Perlu Ulangi).
   - Kartu Hadiah: Rincian perolehan XP (XP soal + bonus tamat) dan Koin.
   - Bilah Progres Level Pemain: Animasi penambahan XP pada bilah level. Jika XP mencukupi ambang batas level baru, muncul pop-up dialog "Selamat! Kamu Naik ke Level X!".
4. Di latar belakang, Controller mengeksekusi `CompleteLevelUseCase` ke SQLite.
5. Pengguna menekan tombol CTA **"Lanjutkan"**:
   - Jika ada level berikutnya yang terbuka: Kembali ke Peta Level atau langsung ke Level berikutnya.
   - Pengguna juga dapat memilih tombol sekunder "Main Ulang" untuk memperbaiki skor.

## 3. Aturan & Invariants
- **Invariant 1:** Eksekusi penyelesaian level, pembukaan level berikutnya, dan pencatatan transaksi reward WAJIB berada dalam **satu transaksi database atomik tunggal** (`database.transaction(...)`).
- **Invariant 2:** Pencatatan reward bersifat idempoten menggunakan `idempotency_key` pada tabel `reward_ledger`. Eksekusi berulang tidak boleh menggandakan saldo koin/XP.
- **Invariant 3:** Rumus reward default (configurable via `game_config.json`):
  - Jawaban Benar = +10 XP
  - Selesai Level = +20 XP
  - Skor Sempurna (100%) = +20 Bonus XP & +10 Koin

## 4. Data Contract (Fields & Relasi Nyata)

### Drift SQLite Schema (`reward_ledger` table)
```sql
CREATE TABLE reward_ledger (
    transaction_id TEXT PRIMARY KEY,
    idempotency_key TEXT UNIQUE NOT NULL, -- Format: {game_id}:{persisted_session_id}:{reward_kind}
    source_type TEXT NOT NULL,           -- 'level_first_clear', 'level_replay', 'daily_challenge'
    xp_amount INTEGER NOT NULL,
    coin_amount INTEGER NOT NULL,
    created_at INTEGER NOT NULL
);
```

### Drift SQLite Update Transaction
```dart
Future<void> completeLevelTransaction({
  required String levelId,
  required String? nextLevelId,
  required int stars,
  required int score,
  required int earnedXp,
  required int earnedCoins,
  required String idempotencyKey,
}) async {
  await db.transaction(() async {
    // 1. Update status level saat ini
    await db.levelProgressDao.upsertLevel(levelId, isCompleted: true, stars: stars, score: score);
    // 2. Buka level berikutnya
    if (nextLevelId != null) {
      await db.levelProgressDao.unlockLevel(nextLevelId);
    }
    // 3. Catat transaksi unik di ledger
    await db.rewardLedgerDao.insertLedger(idempotencyKey, earnedXp, earnedCoins);
    // 4. Update saldo total pemain
    await db.playerProgressDao.incrementXpAndCoins(earnedXp, earnedCoins);
  });
}
```

## 5. Edge Cases
- **Pemain mematikan aplikasi saat animasi perolehan koin berlangsung:** Karena transaksi database telah dieksekusi sebelum animasi, data saldo dan progres level tetap aman dan tersimpan di SQLite.
- **Pemain gagal mencapai threshold kelulusan (skor 0 bintang):** Level berikutnya tetap terkunci, tombol "Coba Lagi" disorot sebagai aksi primer, dan reward koin tidak diberikan.

## 6. Dependency
- `CompleteLevelUseCase` & `RewardLedgerDao`.
- `ProgressionService` (kalkulasi ambang XP ke Level pemain berikutnya).
- `AudioPlayerInterface` (memutar SFX kemenangan `level_complete.mp3`).
- `go_router` (kembali ke `/chapters` atau `/home`).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Menyelesaikan Level Pertama Kali dengan Skor Sempurna
- **Given** pemain mengerjakan Level 1 yang berhadiah dasar 20 XP & 10 Koin dan menjawab seluruh soal dengan benar (3/3).
- **When** layar Result ditampilkan dan transaksi selesai.
- **Then** layar menampilkan 3 bintang emas, saldo bertambah 50 XP (30 soal + 20 level) dan 10 Koin, Level 2 terbuka di database, dan transaksi tercatat di `reward_ledger`.

### Skenario 2: Pencegahan Penggandaan Reward (*Idempotency Test*)
- **Given** transaksi reward untuk Level 1 telah tercatat dengan `idempotency_key = 'history_id:sess_lvl_001:level_clear'`.
- **When** fungsi transaksi dipanggil ulang dengan key yang sama akibat glitch tombol ganda.
- **Then** SQLite menolak penambahan saldo (*unique constraint rollback*) dan saldo pemain tidak berubah ganda.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Result screen dengan rincian XP, Koin, dan kenaikan level pemain.
- **Proposed Staging:**
  - *Fase 1 (MVP):* Kalkulasi skor, animasi bintang, dan komit database atomik.
  - *Future:* Fitur bagikan pencapaian (*Share Result Card*) ke media sosial / WhatsApp.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Reward untuk Main Ulang (*Replay Reward*):** Apakah bermain ulang level yang sudah tamat memberikan koin? (*Usulan:* Berikan 0 Koin dan 20% XP saat main ulang untuk mencegah eksploitasi grinding).
