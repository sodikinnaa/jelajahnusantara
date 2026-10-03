# PRD: Onboarding & Profil Awal

## 1. Tujuan Fitur
Menyambut pengguna baru yang pertama kali menginstal game, memperkenalkan tema petualangan sejarah Indonesia (*Jelajah Nusantara*), mengumpulkan identitas profil lokal awal (nama panggilan/avatar dasar), dan menjelaskan mekanika dasar permainan (Belajar -> Kuis -> XP/Koin) dalam 3 langkah ringkas.

## 2. User Flow Konkret
1. Pengguna membuka aplikasi pertama kali setelah instalasi.
2. `AppBootstrap` mendeteksi bahwa flag `onboarding_completed` pada `SharedPreferences` bernilai `false`.
3. `go_router` mengarahkan pengguna secara otomatis ke rute `/onboarding`.
4. Layar Onboarding menampilkan *carousel slide* (3 langkah visual):
   - **Slide 1:** "Selamat Datang di Jelajah Nusantara!" (Ilustrasi peta dan kepulauan Indonesia).
   - **Slide 2:** "Belajar & Taklukkan Kuis" (Penjelasan membaca materi sejarah lalu menjawab soal trivia).
   - **Slide 3:** "Kumpulkan Koin, XP & Nyawa" (Penjelasan sistem hadiah, naik level, dan menjaga nyawa).
5. Pada akhir Slide 3, terdapat *input field* nama panggilan (default: "Petualang") dan pilihan 3 avatar dasar (Bima, Srikandi, Garuda).
6. Pengguna menekan tombol CTA **"Mulai Petualangan"**.
7. Sistem membuat *record* baru pada tabel SQLite `player_progress`, menyimpan `onboarding_completed = true` di `SharedPreferences`, lalu melakukan `context.go('/home')`.

## 3. Aturan & Invariants
- **Invariant 1:** Pengguna yang telah menyelesaikan onboarding (`onboarding_completed == true`) TIDAK BOLEH pernah diarahkan kembali ke layar onboarding saat meluncurkan aplikasi berikutnya.
- **Invariant 2:** Inisialisasi awal pemain harus bersifat atomik: Level 1, 0 XP, 5 Nyawa (maksimal), 50 Koin (bonus selamat datang).
- **Invariant 3:** Nama panggilan dibatasi 3–20 karakter alfanumerik. Spasi berlebih otomatis di-*trim*. Jika dikosongkan, gunakan default "Petualang Nusantara".

## 4. Data Contract (Fields & Relasi Nyata)

### SharedPreferences (Lightweight Storage)
```text
key: "onboarding_completed" -> bool
key: "app_install_timestamp" -> int (epoch milliseconds)
```

### Drift SQLite Schema (`player_progress` table)
```sql
CREATE TABLE player_progress (
    id TEXT PRIMARY KEY,               -- e.g. "player_local_default"
    nickname TEXT NOT NULL,           -- e.g. "Bima"
    avatar_id TEXT NOT NULL,          -- e.g. "avatar_bima_01"
    current_level INTEGER NOT NULL,   -- default: 1
    total_xp INTEGER NOT NULL,        -- default: 0
    coins INTEGER NOT NULL,           -- default: 50
    current_lives INTEGER NOT NULL,   -- default: 5
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);
```

## 5. Edge Cases
- **Aplikasi ditutup/di-kill di tengah Slide 2:** Status `onboarding_completed` tetap `false`. Saat dibuka kembali, pengguna mengulang onboarding dari awal.
- **Input karakter khusus/emoji berbahaya:** Sanitasi input menghapus tag HTML atau karakter kontrol untuk mencegah error rendering di UI.
- **Storage perangkat penuh:** Tangani `IOException` secara anggun dengan dialog peringatan ramah pengguna.

## 6. Dependency
- `SharedPreferences` (penyimpanan flag onboarding).
- `Drift SQLite` (`PlayerProgressDao` untuk inisialisasi baris pemain).
- `go_router` (navigasi deklaratif dan route guard).
- `BrandPack` (aset ilustrasi onboarding `assets/brands/history/images/onboarding_*.webp`).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Penyelesaian Onboarding Pertama Kali
- **Given** aplikasi baru diinstal dan database lokal masih kosong (`onboarding_completed == false`).
- **When** pengguna melewati slide 1-3, memasukkan nama "GajahMada", dan menekan "Mulai Petualangan".
- **Then** sistem menyimpan `onboarding_completed = true` di SharedPreferences, membuat baris pemain dengan `nickname = 'GajahMada'`, `coins = 50`, `current_lives = 5`, dan rute berpindah ke `/home`.

### Skenario 2: Launch Ulang Setelah Onboarding Selesai
- **Given** pengguna telah menyelesaikan onboarding (`onboarding_completed == true`).
- **When** aplikasi dibuka kembali dari keadaan tertutup (*cold boot*).
- **Then** `AppBootstrap` langsung mengarahkan rute ke `/home` tanpa menampilkan layar Onboarding.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Onboarding lokal sederhana dengan pengenalan game dan nama pemain.
- **Proposed Staging:**
  - *Fase 1 (MVP):* Onboarding lokal 3 slide, nama & avatar default, data tersimpan di SQLite lokal.
  - *Future:* Cloud Sign-In (Google Play Games), sinkronisasi akun antar perangkat, pemilihan preferensi tingkat kesulitan.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Bonus Koin Awal:** Apakah pemain baru diberi modal 50 Koin atau 0 Koin? (*Usulan:* Berikan 50 Koin agar pemain dapat mencoba fitur bantuan Hint di kuis pertama).
