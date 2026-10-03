# PRD: Navigasi Chapter & Peta Level

## 1. Tujuan Fitur
Menyediakan antarmuka visual berbasis peta (*level progression map*) yang memvisualisasikan perjalanan belajar pemain melintasi babak sejarah Nusantara. Menampilkan daftar Chapter dan rute jalan level yang menghubungkan level terkunci (*locked*), level aktif (*unlocked*), dan level selesai (*completed*) lengkap dengan perolehan bintang (1–3 bintang).

## 2. User Flow Konkret
1. Pengguna membuka menu Peta/Chapter dari Home atau menekan tombol navigasi babak.
2. Layar menampilkan daftar Chapter (`chapters.json`) dengan status gembok/terbuka.
3. Pengguna memilih Chapter 1: "Kerajaan Nusantara".
4. Layar Peta Level menampilkan jalur berliku dengan simpul-simpul level (Level 1 hingga Level 10):
   - Level 1: Ikon Candi selesai dengan 3 bintang emas.
   - Level 2: Simpul aktif berdenyut dengan indikator pin "Di Sini".
   - Level 3–10: Simpul berwarna abu-abu dengan ikon gembok terkunci.
5. Pengguna menekan simpul Level 2:
   - Sistem memvalidasi prasyarat (`is_unlocked == true`).
   - Dialog pratinjau level muncul: Menampilkan judul materi, ringkasan misi, dan potensi hadiah (+20 XP, +10 Koin).
   - Pengguna menekan "Mulai": Router membuka `/lesson/:lessonId`.
6. Pengguna menekan simpul Level 3 (terkunci):
   - Simpul bergetar halus (*haptic shake*) dan muncul *tooltip*: "Selesaikan Level 2 untuk membuka level ini!".

## 3. Aturan & Invariants
- **Invariant 1:** Level $N$ DILARANG terbuka jika Level $N-1$ belum berstatus `is_completed == true` (kecuali Level 1 yang selalu terbuka secara default).
- **Invariant 2:** Chapter $M$ DILARANG terbuka jika Chapter $M-1$ belum menyelesaikan minimal prasyarat kelulusan (misal: 100% level selesai atau threshold bintang).
- **Invariant 3:** Status bintang level bersifat non-regresif: jika pemain memainkan ulang level dan mendapat 1 bintang, perolehan bintang tertinggi sebelumnya (misal 3 bintang) TIDAK BOLEH berkurang.

## 4. Data Contract (Fields & Relasi Nyata)

### Content Pack: `chapters.json`
```json
[
  {
    "id": "chapter_hist_01",
    "order": 1,
    "title": "Kerajaan Nusantara",
    "description": "Menelusuri masa kejayaan kerajaan Hindu-Buddha dan Islam di Nusantara.",
    "icon": "assets/content/history_id/images/chapters/chapter_01.webp",
    "totalLevels": 10
  }
]
```

### Content Pack: `levels.json`
```json
[
  {
    "id": "level_hist_001",
    "chapterId": "chapter_hist_01",
    "order": 1,
    "title": "Kerajaan Kutai",
    "description": "Bukti tertua pengaruh Hindu di kepulauan Nusantara.",
    "lessonId": "lesson_hist_001",
    "questionIds": ["q_hist_001", "q_hist_002", "q_hist_003"],
    "xpReward": 20,
    "coinReward": 10,
    "unlockRequirement": null
  },
  {
    "id": "level_hist_002",
    "chapterId": "chapter_hist_01",
    "order": 2,
    "title": "Kerajaan Tarumanegara",
    "description": "Prasasti Ciaruteun dan jejak kejayaan Raja Purnawarman.",
    "lessonId": "lesson_hist_002",
    "questionIds": ["q_hist_004", "q_hist_005", "q_hist_006"],
    "xpReward": 20,
    "coinReward": 10,
    "unlockRequirement": "level_hist_001"
  }
]
```

### Drift SQLite Schema (`level_progress` table)
```sql
CREATE TABLE level_progress (
    level_id TEXT PRIMARY KEY,
    chapter_id TEXT NOT NULL,
    is_unlocked BOOLEAN NOT NULL DEFAULT 0,
    is_completed BOOLEAN NOT NULL DEFAULT 0,
    best_score INTEGER NOT NULL DEFAULT 0,
    stars INTEGER NOT NULL DEFAULT 0, -- 0 to 3
    first_completed_at INTEGER,
    last_played_at INTEGER
);
```

## 5. Edge Cases
- **Pembaruan Content Pack menyisipkan level baru di tengah rute:** Validasi schema startup memeriksa relasi `unlockRequirement` yang konsisten dan mempertahankan progres level yang telah diselesaikan pemain.
- **Pemain menekan level terkunci saat offline:** Validasi dilakukan sepenuhnya pada state SQLite lokal tanpa memerlukan koneksi jaringan.

## 6. Dependency
- `IContentRepository` (memuat `chapters.json` dan `levels.json`).
- `IProgressRepository` (membaca tabel `level_progress`).
- `go_router` (navigasi ke `/lesson/:lessonId`).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Level Baru Terbuka Setelah Level Sebelumnya Selesai
- **Given** pemain baru menyelesaikan Level 1 dengan skor 100%.
- **When** layar Peta Level dibuka.
- **Then** Level 1 menampilkan 3 bintang dan status selesai, sedangkan Level 2 berubah status menjadi `is_unlocked = true` dan dapat diklik.

### Skenario 2: Mencegah Akses ke Level Terkunci
- **Given** Level 3 berstatus terkunci (`is_unlocked == false`).
- **When** pemain menekan simpul Level 3.
- **Then** router TIDAK berpindah halaman, dan UI menampilkan pesan peringatan bahwa Level 2 harus diselesaikan terlebih dahulu.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** 1 Chapter dengan 10 level terhubung berurutan.
- **Proposed Staging:**
  - *Fase 1 (MVP):* Peta rute linier 10 level untuk Chapter 1 (Kerajaan Nusantara).
  - *Future:* Peta kepulauan Indonesia interaktif dengan 8 Chapter (±100 level) dan efek partikel awan.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Kriteria Pembukaan Chapter Baru:** Apakah chapter berikutnya otomatis terbuka jika semua level selesai, atau membutuhkan minimal perolehan 20 bintang? (*Usulan:* Cukup selesaikan semua level agar tidak menghambat pemain yang ingin lanjut belajar).
