# PRD: Profil Pemain & Statistik

## 1. Tujuan Fitur
Menampilkan identitas pemain, statistik pencapaian belajar secara komprehensif, dan memfasilitasi kustomisasi avatar visual. Beroperasi 100% secara offline dengan mengagregasi data dari SQLite lokal.

> [!NOTE]
> Fitur Layar Profil (*Profile Screen*) secara eksplisit terdaftar dalam **konep.md Bab 46 (MVP Screen)** sebagai bagian dari kebutuhan MVP yang diminta.

## 2. User Flow Konkret
1. Pengguna menekan ikon Avatar/Nama di Home atau memilih menu Profil di bottom navigation.
2. Router membuka rute `/profile`.
3. Layar Profil menampilkan:
   - Header: Avatar besar aktif, nama pemain, badge Player Level, dan tombol ganti nama (*Edit Nickname*).
   - Kisi Statistik Pembelajaran (*Statistics Grid*):
     - Total Level Selesai (misal: "8 / 10 Level").
     - Total XP yang dikumpulkan (misal: "1.450 XP").
     - Saldo Koin saat ini (misal: "🪙 120").
     - Rekor Streak Terpanjang (misal: "🔥 7 Hari").
     - Total Bintang Emas yang diperoleh (misal: "⭐ 22 Bintang").
   - Galeri Avatar (*Avatar Picker Carousel*): Daftar avatar budaya Nusantara yang dapat dipilih (Bima, Srikandi, Pangeran Diponegoro, Cut Nyak Dien).
4. Pengguna memilih avatar baru dan menekan "Simpan":
   - State `player_progress` diperbarui di SQLite.
   - Seluruh avatar di Home dan Top Bar langsung berubah seketika.

## 3. Aturan & Invariants
- **Invariant 1:** Seluruh kalkulasi statistik wajib dihitung secara deterministik dari database lokal SQLite (`level_progress`, `reward_ledger`, `streak_record`).
- **Invariant 2:** Penggantian avatar dan nama pemain tidak boleh menghapus atau mereset progres permainan apa pun.
- **Invariant 3:** Nama panggilan dibatasi minimal 3 dan maksimal 20 karakter alfanumerik.

## 4. Data Contract (Fields & Relasi Nyata)

### Drift SQLite Schema Update (`player_progress`)
```sql
-- Membaca baris pemain aktif
SELECT nickname, avatar_id, current_level, total_xp, coins FROM player_progress WHERE id = 'player_local_default';
```

### Agregasi Statistik dari Database
- `COUNT(*) FROM level_progress WHERE is_completed = 1` -> Total Level Selesai.
- `SUM(stars) FROM level_progress` -> Total Bintang.
- `longest_streak FROM streak_record` -> Rekor Streak.

## 5. Edge Cases
- **Pemain memasukkan nama kosong atau hanya spasi:** Validasi form menolak input dan mempertahankan nama sebelumnya.
- **Aset avatar baru ditambahkan melalui pembaruan aplikasi:** Jika `avatar_id` lama tidak ditemukan, sistem fallback ke avatar default `avatar_bima_01`.

## 6. Dependency
- `PlayerProgressDao`, `LevelProgressDao`, `StreakDao`.
- `go_router` (rute `/profile`).
- `BrandPack` (aset gambar avatar di `assets/brands/history/images/avatars/`).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Menampilkan Statistik Akurat Pemain
- **Given** database lokal mencatat pemain telah menyelesaikan 4 level dengan total 11 bintang.
- **When** pemain membuka layar Profil.
- **Then** widget statistik menampilkan "4 Level Selesai" dan "11 Bintang Emas" secara tepat.

### Skenario 2: Mengganti Avatar Pemain
- **Given** avatar pemain saat ini adalah `avatar_bima_01`.
- **When** pemain memilih avatar `avatar_srikandi_02` dan menekan "Simpan".
- **Then** kolom `avatar_id` di tabel SQLite diperbarui menjadi `avatar_srikandi_02`, dan avatar di layar Home langsung ter-update.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Layar Profil termasuk dalam daftar layar minimal MVP (Bab 46).
- **Proposed Staging:**
  - *Fase 1 (MVP):* Profil lokal lengkap dengan statistik agregat dan pemilih avatar dasar.
  - *Future:* Fitur Ekspor/Impor berkas save data lokal (JSON backup) dan sinkronisasi Google Play Games.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Monetisasi Avatar:** Apakah avatar premium dapat dibeli dengan Koin virtual game? (*Usulan:* Sediakan 3 avatar gratis di MVP; avatar pahlawan khusus dapat dibuka dengan menuntaskan Chapter tertentu).
