# PRD: Offline Progress & Storage (Non-Visual)

## 1. Tujuan Fitur
Menjamin bahwa seluruh putaran inti permainan (*Core Educational Loop*: Membaca Lesson, Menjawab Kuis, Mendapatkan Skor/XP/Koin, Membuka Level, Memperbarui Streak, dan Meraih Pencapaian) dapat berjalan **100% secara mandiri tanpa memerlukan koneksi internet**. Menggunakan arsitektur penyimpanan lokal tangguh berbasis Drift (SQLite) dengan mode WAL (*Write-Ahead Logging*).

> [!NOTE]
> Fitur ini adalah spesifikasi arsitektur data dan *background service* (Non-Visual), bukan merupakan layar antarmuka pengguna tersendiri.

## 2. Alur Sistem Konkret (System Flow)
1. Aplikasi diluncurkan dalam mode Pesawat (*Airplane Mode*).
2. `AppBootstrap` menginisialisasi berkas SQLite `app_database.sqlite` di direktori aplikasi internal perangkat via `path_provider`.
3. Seluruh berkas konfigurasi, materi pembelajaran, dan kuis dibaca langsung dari arsip lokal aplikasi (`AssetBundle`).
4. Ketika kuis diselesaikan, seluruh mutasi data (update progres, penambahan reward ledger, update streak) dieksekusi secara lokal di SQLite.
5. Pada V1, seluruh fungsionalitas game beroperasi 100% lokal tanpa dependensi jaringan eksternal apa pun (SDK iklan ditiadakan di V1 dan ditunda ke V2).

## 3. Aturan & Invariants
- **Invariant 1:** TIDAK BOLEH ADA panggilan API jaringan yang memblokir jalannya pembacaan materi, pengerjaan kuis, atau transisi layar.
- **Invariant 2:** Integritas data lokal dilindungi oleh transaksi SQLite: jika aplikasi ditutup paksa di tengah penyimpanan, database melakukan *rollback* otomatis sehingga tidak ada data korup sebagian (*partial state*).
- **Invariant 3:** **Keterbatasan Waktu Offline (Offline Clock Limitations):** Aplikasi offline murni tidak dapat 100% kebal terhadap manipulasi jam perangkat (*device clock tampering*). Monotonic clock Android (`elapsedRealtime`) akan ter-reset saat HP di-reboot. Sistem mengimplementasikan toleransi heuristik berbasis pencatatan `last_known_wall_clock`.

## 4. Data Contract (Fields & Relasi Nyata)

### Database File Configuration (Drift)
- **Engine DB:** SQLite v3.x via `drift` dan `sqlite3_flutter_libs`.
- **Pragma Settings:**
  ```sql
  PRAGMA journal_mode = WAL;
  PRAGMA synchronous = NORMAL;
  PRAGMA foreign_keys = ON;
  ```

### Tabel yang Wajib Ada di SQLite
1. `player_progress`: Menyimpan identitas lokal, level pemain, XP, dan saldo koin.
2. `level_progress`: Menyimpan status buka/tamat dan skor per level.
3. `reward_ledger`: Menyimpan riwayat transaksi reward secara idempoten.
4. `streak_record`: Menyimpan jejak streak harian.
5. `achievement_progress`: Menyimpan kemajuan lencana pencapaian.
6. `daily_challenge_record`: Menyimpan status tantangan tanggal tertentu.
7. `lives_timer`: Menyimpan status regenerasi nyawa dan timestamp waktu lokal.

## 5. Edge Cases
- **Penyimpanan memori internal perangkat hampir penuh (<5MB tersisa):** Tangani error SQLite `SQLITE_FULL` secara anggun dengan memunculkan notifikasi kepada pengguna untuk membersihkan memori HP.
- **Migrasi Skema Database saat update aplikasi:** Menggunakan strategi migrasi non-destruktif (`MigrationStrategy` Drift) yang mempertahankan progres pemain lama.

## 6. Dependency
- `drift`, `drift_dev`, `sqlite3_flutter_libs`.
- `path_provider` (lokasi direktori penyimpanan lokal OS).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Siklus Penuh Gameplay dalam Kondisi Offline Murni
- **Given** perangkat tidak memiliki koneksi internet sama sekali (*offline / airplane mode*).
- **When** pemain membuka aplikasi, membaca lesson, mengerjakan kuis, dan menyelesaikan level.
- **Then** seluruh proses berjalan lancar tanpa error network, progres tersimpan di SQLite, dan level berikutnya berhasil terbuka.

### Skenario 2: Persistensi Data Setelah Aplikasi Dimatikan
- **Given** pemain telah menyelesaikan Level 1 dan memperoleh 50 XP dalam mode offline.
- **When** aplikasi di-kill dari task manager dan diluncurkan kembali.
- **Then** data pada layar Home tetap menunjukkan Level 2 terbuka dan saldo XP tetap 50.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Penyimpanan offline untuk core gameplay, lesson, quiz, XP, coin, lives, streak, dan achievement.
- **Proposed Staging:**
  - *Fase 1 (MVP):* Offline-first 100% menggunakan Drift SQLite lokal.
  - *Future:* Sinkronisasi opsional ke cloud database saat terhubung ke internet.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Batas Ukuran Database Maksimal:** Apakah perlu pembersihan berkas log secara berkala? (*Usulan:* Karena hanya menyimpan progres teks sederhana, ukuran DB diperkirakan < 5 MB untuk 100 level, sehingga tidak memerlukan auto-purge agresif).
