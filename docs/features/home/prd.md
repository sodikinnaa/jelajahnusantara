# PRD: Home Dashboard

## 1. Tujuan Fitur
Menjadi pusat navigasi utama dan dasbor pemain yang menyajikan ringkasan progres secara instan: status Level Pemain, bilah progres XP, saldo Koin, sisa Nyawa beserta hitung mundur regenerasi, indikator Daily Streak, tombol aksi utama (*Continue Learning CTA*) untuk melanjutkan level terakhir yang terbuka, kartu Tantangan Harian (*Daily Challenge*), serta akses cepat ke Peta Chapter, Pencapaian, Profil, dan Pengaturan.

## 2. User Flow Konkret
1. Pengguna masuk ke layar Home setelah proses Onboarding atau saat membuka aplikasi.
2. Home Controller (`PlayerProgressNotifier`) memuat data terbaru dari SQLite.
3. Bilah status atas (*Top Bar*) menampilkan:
   - Avatar pemain dan nama panggilan.
   - Badge Level Pemain (misal: "Level 1").
   - Progress Bar XP (misal: "50 / 100 XP").
   - Ikon Koin dan jumlah saldo (misal: "🪙 50").
   - Ikon Hati dan jumlah nyawa (misal: "❤️ 5").
   - Ikon Api Streak (misal: "🔥 1").
4. Di bagian tengah layar, kartu **"Lanjutkan Perjalanan"** menampilkan level aktif berikutnya (misal: "Level 2: Candi Borobudur") beserta persentase kelulusan chapter.
5. Pengguna menekan tombol **"Lanjutkan Perjalanan"**:
   - Jika Nyawa > 0: Router membuka `/level/:id/lesson`.
   - Jika Nyawa == 0: Muncul dialog peringatan "Nyawa Habis! Tunggu regenerasi atau isi ulang dengan Koin".
6. Di bagian bawah, terdapat banner kartu *Daily Challenge* dan bilah navigasi bawah (*Bottom Navigation Bar*).

## 3. Aturan & Invariants
- **Invariant 1:** Nilai stats di Home harus selalu sinkron dengan state SQLite terkini (reaktif via Riverpod stream/state notifier).
- **Invariant 2:** Tombol "Lanjutkan Perjalanan" harus selalu mengarah ke level terendah yang berstatus `is_unlocked == true` dan `is_completed == false`. Jika semua level dalam chapter selesai, arahkan ke chapter berikutnya.
- **Invariant 3:** Jumlah nyawa yang ditampilkan tidak boleh melebihi `maxLives` (5) atau bernilai negatif.

## 4. Data Contract (Fields & Relasi Nyata)

### View State Model (`HomeViewState`)
```dart
class HomeViewState {
  final String nickname;
  final String avatarPath;
  final int playerLevel;
  final int currentXp;
  final int nextLevelXpRequired;
  final int coins;
  final int lives;
  final int? secondsToNextLife;
  final int streakDays;
  final String nextLevelId;
  final String nextLevelTitle;
  final double chapterProgressFraction;
}
```

### Sumber Relasi Data SQLite
- `player_progress`: Menyediakan `nickname`, `avatar_id`, `current_level`, `total_xp`, `coins`.
- `lives_timer`: Menyediakan `current_lives` dan sisa detik regenerasi.
- `streak_record`: Menyediakan `current_streak`.
- `level_progress`: Menentukan `nextLevelId` berdasarkan level aktif pertama yang belum tamat.

## 5. Edge Cases
- **Pemain menyelesaikan seluruh 100 level game:** Tombol "Lanjutkan Perjalanan" berubah menjadi "Semua Level Selesai! Main Ulang Chapter" atau diarahkan ke *Free Play / Daily Challenge*.
- **Pemain menekan tombol CTA berulang kali secara cepat (*rapid tapping*):** Throttle/debounce navigasi selama 500ms untuk mencegah navigasi ganda di go_router.
- **Data korup atau level aktif tidak ditemukan:** Fallback otomatis ke Level 1 (`level_001`).

## 6. Dependency
- `PlayerProgressNotifier`, `LivesNotifier`, `StreakNotifier` (Riverpod).
- `go_router` (navigasi ke `/level/:id`, `/chapters`, `/profile`, `/settings`).
- `ProgressionService` (kalkulasi level berdasarkan XP).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Tampilan Dashboard dengan Data Valid
- **Given** database lokal memiliki pemain dengan Level 2, 120 XP, 50 Koin, 5 Nyawa, dan Streak 3 hari.
- **When** layar Home selesai dimuat.
- **Then** bilah status atas menampilkan Level 2, 50 Koin, 5 Nyawa, Streak 3 hari, dan tombol CTA mengarah ke level aktif berikutnya.

### Skenario 2: Interaksi CTA Ketika Nyawa Kosong
- **Given** saldo nyawa pemain adalah 0 (`lives == 0`).
- **When** pemain menekan tombol "Lanjutkan Perjalanan".
- **Then** sistem TIDAK membuka layar kuis, melainkan menampilkan pop-up dialog "Nyawa Habis" dengan opsi isi ulang.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Home menampilkan Avatar, Nama, Player Level, XP, Koin, Lives, Streak, Continue Learning, dan Daily Challenge.
- **Proposed Staging:**
  - *Fase 1 (MVP):* Dashboard lengkap dengan navigasi fungsional ke 10 level pertama.
  - *Future:* Widget mini-leaderboard teman atau event mingguan musiman.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Tampilan Iklan Banner di Home (V2):** Keputusan V1 adalah 100% tanpa iklan. Pada V2, diusulkan tetap tidak memasang banner di Home agar UX tetap bersih, elegan, dan fokus edukasi.
