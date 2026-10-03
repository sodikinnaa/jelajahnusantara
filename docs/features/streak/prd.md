# PRD: Daily Streak & Hadiah Harian

## 1. Tujuan Fitur
Mendorong kebiasaan belajar harian (*daily habit formation*) dengan memberikan apresiasi kepada pengguna yang konsisten membuka aplikasi dan menyelesaikan minimal satu level setiap hari kalender. Menampilkan penghitung streak (🔥 1, 🔥 2, ...) dan memberikan hadiah bonus Koin/XP saat mencapai tonggak hari tertentu (3, 7, 14, dan 30 hari berturut-turut).

## 2. User Flow Konkret
1. Pengguna membuka aplikasi dan menyelesaikan minimal 1 level pembelajaran pada hari ini.
2. `CompleteLevelUseCase` memicu `ProcessDailyStreakUseCase`.
3. Sistem membandingkan tanggal kalender hari ini (`today`) dengan `last_completed_date`:
   - **Kasus A (Hari yang Sama):** Streak tetap sama, tidak ada penambahan dobel.
   - **Kasus B (Tepat 1 Hari Setelahnya):** Streak bertambah +1 (misal dari 6 ke 7).
   - **Kasus C (Lebih dari 1 Hari / Bolong):** Streak terputus dan di-reset kembali menjadi 1.
4. Jika hari ini mencapai tonggak hadiah (*Milestone* misal Hari ke-7):
   - Muncul dialog perayaan **"Luar Biasa! Streak 7 Hari Tercapai!"**.
   - Pengguna menekan tombol "Klaim Hadiah".
   - Sistem mencatat transaksi hadiah di `reward_ledger` dan menambahkan 50 Koin ke saldo pemain.

## 3. Aturan & Invariants
- **Invariant 1:** Penambahan streak bersifat idempoten per hari kalender lokal (`idempotency_key: "streak_YYYY-MM-DD"`). Menyelesaikan banyak level dalam satu hari yang sama TIDAK BOLEH menaikkan streak lebih dari satu kali.
- **Invariant 2:** Penghitungan tanggal harian menggunakan tanggal kalender lokal perangkat pemain (`DateTime(now.year, now.month, now.day)`).
- **Invariant 3:** Hadiah milestone pada hari yang sama hanya dapat diklaim tepat satu kali.

## 4. Data Contract (Fields & Relasi Nyata)

### Drift SQLite Schema (`streak_record` table)
```sql
CREATE TABLE streak_record (
    id TEXT PRIMARY KEY,                         -- e.g. "player_streak_default"
    current_streak INTEGER NOT NULL DEFAULT 0,
    longest_streak INTEGER NOT NULL DEFAULT 0,
    last_completed_date TEXT,                   -- ISO format "YYYY-MM-DD"
    last_claimed_milestone INTEGER DEFAULT 0,
    updated_at INTEGER NOT NULL
);
```

### Konfigurasi Milestone Hadiah (`game_config.json`)
```json
{
  "streakMilestones": [
    {"days": 3, "rewardCoins": 20, "rewardXp": 50},
    {"days": 7, "rewardCoins": 50, "rewardXp": 100},
    {"days": 14, "rewardCoins": 100, "rewardXp": 250},
    {"days": 30, "rewardCoins": 250, "rewardXp": 500}
  ]
}
```

## 5. Edge Cases
- **Pengguna bermain pada pukul 23:59 dan kuis selesai pukul 00:01:** Tanggal penyelesaian dicatat berdasarkan waktu saat level selesai diselesaikan (hari baru), sehingga streak langsung terhitung untuk hari baru tersebut.
- **Pengguna berpindah zona waktu internasional (*Timezone Shift*):** Selama format tanggal `YYYY-MM-DD` yang dihitung perangkat berjarak tepat 1 hari kalender dari tanggal terakhir, streak tetap sah.

## 6. Dependency
- `IStreakRepository`, `IRewardLedgerRepository`.
- `CompleteLevelUseCase`.
- `AudioPlayerInterface` (SFX klaim hadiah harian).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Penambahan Streak di Hari Berturut-turut
- **Given** pemain memiliki streak 6 hari dan `last_completed_date` adalah kemarin (`2026-10-01`).
- **When** pemain menyelesaikan Level 1 hari ini (`2026-10-02`).
- **Then** `current_streak` bertambah menjadi 7, pop-up hadiah 7 hari muncul, dan `last_completed_date` diperbarui menjadi `2026-10-02`.

### Skenario 2: Streak Terputus Akibat Melewatkan Hari
- **Given** `last_completed_date` pemain tercatat 3 hari yang lalu.
- **When** pemain menyelesaikan level hari ini.
- **Then** `current_streak` di-reset menjadi 1, dan `longest_streak` tetap mempertahankan rekor tertinggi sebelumnya.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Penghitung streak dan reward tonggak 3, 7, 14, 30 hari.
- **Proposed Staging:**
  - *Fase 1 (MVP):* Pelacakan streak lokal dan klaim hadiah SQLite.
  - *Future:* Item "Pelindung Streak (*Streak Freeze*)" yang dapat dibeli dengan Koin untuk memaafkan 1 hari bolong.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Toleransi Keterlambatan (*Grace Period*):** Apakah ada toleransi 1–2 jam setelah pergantian tengah malam? (*Usulan:* Tidak perlu di MVP untuk kesederhanaan logika offline; gunakan pergantian jam 00:00 lokal).
