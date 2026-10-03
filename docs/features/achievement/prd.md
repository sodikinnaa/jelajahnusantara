# PRD: Sistem Pencapaian (Achievements)

## 1. Tujuan Fitur
Menyediakan sistem pengakuan dan penghargaan berbasis data (*data-driven achievements*) yang memotivasi pemain untuk mengeksplorasi seluruh konten pembelajaran. Daftar pencapaian dibaca dari `achievements.json`, melacak event kemajuan pemain secara otomatis, dan memberikan reward berupa Koin saat target tercapai.

## 2. User Flow Konkret
1. Pengguna membuka menu "Pencapaian" dari Home atau Profil.
2. Router membuka `/achievements`.
3. Layar menyajikan daftar lencana (*badges*) yang terbagi dalam 3 status:
   - **Dapat Diklaim:** Lencana bercahaya dengan tombol hijau "Klaim".
   - **Sedang Berjalan:** Menampilkan progress bar (misal: "Selesaikan 10 Level [ 7 / 10 ]").
   - **Terkunci / Selesai:** Lencana abu-abu (terkunci) atau lencana bertanda centang emas (sudah diklaim).
4. Pengguna menekan tombol "Klaim" pada lencana yang selesai:
   - Animasi perolehan koin muncul disertai SFX `achievement.mp3`.
   - Saldo koin bertambah di SQLite, status pencapaian diperbarui menjadi `is_claimed = true`.
   - Tombol berubah menjadi teks permanen "Selesai".

## 3. Aturan & Invariants
- **Invariant 1:** Seluruh pencapaian bersifat *content-driven* (didefinisikan di `achievements.json`), core engine DILARANG melakukan hardcode daftar prestasi.
- **Invariant 2:** Setiap reward pencapaian HANYA DAPAT DIKLAIM SATU KALI (`is_claimed == true`).
- **Invariant 3:** Penambahan progress pencapaian terjadi otomatis melalui event listener terpusat saat level selesai atau kuis terjawab.

## 4. Data Contract (Fields & Relasi Nyata)

### Content Pack: `achievements.json`
```json
[
  {
    "id": "ach_complete_10",
    "title": "Pejuang Pemula",
    "description": "Selesaikan 10 level sejarah Nusantara.",
    "criteriaType": "levels_completed",
    "targetCount": 10,
    "rewardCoins": 100,
    "icon": "assets/content/history_id/images/achievements/badge_novice.webp"
  },
  {
    "id": "ach_perfect_5",
    "title": "Pakar Sejarah",
    "description": "Raih skor sempurna 100% pada 5 level berbeda.",
    "criteriaType": "perfect_levels",
    "targetCount": 5,
    "rewardCoins": 150,
    "icon": "assets/content/history_id/images/achievements/badge_expert.webp"
  }
]
```

### Drift SQLite Schema (`achievement_progress` table)
```sql
CREATE TABLE achievement_progress (
    achievement_id TEXT PRIMARY KEY,
    current_count INTEGER NOT NULL DEFAULT 0,
    target_count INTEGER NOT NULL,
    is_unlocked BOOLEAN NOT NULL DEFAULT 0,
    is_claimed BOOLEAN NOT NULL DEFAULT 0,
    unlocked_at INTEGER,
    claimed_at INTEGER
);
```

## 5. Edge Cases
- **Pembaruan konten menambah target pencapaian baru:** Sinkronisasi startup mencocokkan `achievements.json` dengan tabel SQLite tanpa mereset pencapaian yang sudah diklaim pengguna.
- **Pengguna menekan tombol klaim berulang kali secara cepat:** Status `is_claimed` di-lock seketika pada frame pertama untuk mencegah klaim ganda.

## 6. Dependency
- `IContentRepository` (memuat berkas `achievements.json`).
- `IAchievementRepository` & `RewardLedgerDao`.
- `go_router` (navigasi ke `/achievements`).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Kemajuan dan Pembukaan Pencapaian
- **Given** pencapaian `ach_complete_10` memiliki target 10 level dan saat ini pemain telah menyelesaikan 9 level.
- **When** pemain berhasil menyelesaikan level ke-10.
- **Then** sistem memperbarui `current_count = 10`, mengubah `is_unlocked = true`, dan lencana dapat diklaim di UI.

### Skenario 2: Klaim Hadiah Koin Bersifat Satu Kali
- **Given** pencapaian `ach_complete_10` berstatus `is_unlocked == true` dan `is_claimed == false`.
- **When** pemain menekan tombol "Klaim".
- **Then** saldo koin pemain bertambah 100 Koin di `player_progress`, transaksi tercatat di `reward_ledger`, dan status berubah menjadi `is_claimed = true`.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Pencapaian data-driven tersimpan di JSON dan SQLite.
- **Proposed Staging:**
  - *Fase 1 (MVP):* 5–10 pencapaian dasar tersimpan lokal.
  - *Future:* Integrasi Google Play Games Services Leaderboard & Achievements.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Notifikasi Pencapaian Terbuka:** Apakah memunculkan banner mengambang (*in-game toast*) saat kuis selesai jika achievement terbuka? (*Usulan:* Ya, tampilkan toast ringkas di layar Result).
