# PRD: Sistem Nyawa (Lives & Hearts)

## 1. Tujuan Fitur
Seluruh interval regenerasi 20 menit, harga refill 50 Koin, dan penghentian sesi di bawah adalah contoh USULAN, belum keputusan final. Keputusan user yang final hanya V1 tanpa iklan dan iklan ditunda ke V2. Acceptance fixtures menggunakan konfigurasi contoh, bukan persetujuan ekonomi game.

Menjadi mekanika pembatas kegagalan dan pendorong gamifikasi. Pemain memiliki saldo maksimal 5 nyawa (❤️). Setiap kesalahan dalam menjawab kuis memotong 1 nyawa. Nyawa beregenerasi secara otomatis seiring waktu (+1 nyawa setiap 20 menit) saat berada di bawah kapasitas maksimal, atau dapat diisi ulang seketika menggunakan Koin virtual game.

> [!NOTE]
> **KEPUTUSAN V1 NO ADS:** Pada Versi 1, pengisian nyawa murni mengandalkan regenerasi waktu dan penukaran Koin virtual. Opsi penambahan nyawa via menonton iklan (*Rewarded Ads*) ditunda ke **Versi 2 (V2)**.

## 2. User Flow Konkret
1. Pengguna membuka kuis dengan saldo nyawa saat ini (misal 5/5).
2. Di dalam kuis, pengguna menjawab salah -> Saldo berkurang menjadi 4/5. Timer regenerasi (20 menit) mulai berjalan di latar belakang.
3. Jika pengguna terus salah hingga nyawa mencapai 0:
   - Sesi kuis dihentikan.
   - Muncul dialog modal **"Nyawa Kamu Habis!"**.
   - Dialog menyajikan sisa waktu hitung mundur regenerasi nyawa berikutnya (misal: "18:42 hingga +1 Nyawa").
   - Opsi Tindakan (V1):
     - **"Gunakan 50 Koin"**: Mengisi penuh nyawa menjadi 5/5 seketika.
     - **"Kembali ke Menu"**: Menutup kuis dan kembali ke Home. Pengguna tetap bebas membaca materi *Lesson* kapan saja.
   *(Catatan Desain V1: Tombol tonton iklan tidak ditampilkan pada antarmuka rilis V1).*

## 3. Aturan & Invariants
- **Invariant 1:** Nilai nyawa wajib berada pada rentang $0 \le \text{currentLives} \le \text{maxLives}$ (default: 5).
- **Invariant 2:** Fitur nyawa dapat dinonaktifkan sepenuhnya secara fleksibel melalui `livesEnabled: false` pada `game_config.json` tanpa merusak alur kuis.
- **Invariant 3:** **Membaca materi Lesson TIDAK BOLEH diblokir oleh kondisi nyawa 0.** Nyawa hanya diperlukan untuk memulai dan menjawab kuis evaluasi.
- **Invariant 4:** Pada V1, sistem nyawa beroperasi 100% mandiri secara offline tanpa memerlukan koneksi jaringan atau SDK iklan.

## 4. Data Contract (Fields & Relasi Nyata)

### Game Config: `game_config.json`
```json
{
  "livesEnabled": true,
  "maxLives": 5,
  "lifeRegenerationSeconds": 1200,
  "refillCostCoins": 50
}
```

### Drift SQLite Schema (`lives_timer` table)
```sql
CREATE TABLE lives_timer (
    id TEXT PRIMARY KEY,                       -- e.g. "player_lives_state"
    current_lives INTEGER NOT NULL DEFAULT 5,
    last_decrement_epoch INTEGER NOT NULL,     -- timestamp saat nyawa terakhir berkurang
    last_sync_wall_clock INTEGER NOT NULL      -- pendeteksi manipulasi jam offline
);
```

## 5. Edge Cases
- **Pemain memajukan jam HP untuk memicu regenerasi instan (*Device Clock Exploit*):**
  - *Batasan Offline:* Monotonic clock Android ter-reset saat reboot; proteksi murni offline tidak 100% sempurna tanpa server.
  - *Mitigasi:* Sistem membandingkan waktu sekarang dengan `last_sync_wall_clock`. Jika waktu berjalan mundur (*time rollback*), timer dibekukan sementara.
- **Pengguna menekan tombol "Isi Koin" saat koin tidak mencukupi:** Tombol dinonaktifkan atau menampilkan pesan "Koin tidak cukup!".

## 6. Dependency
- `ILivesRepository` & `LivesNotifier`.
- `PlayerProgressDao` (pemotongan koin untuk isi ulang).
- `AudioPlayerInterface` (SFX pengurangan nyawa dan pengisian nyawa).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Regenerasi Nyawa Berdasarkan Waktu Berlalu
- **Given** pemain memiliki 3 nyawa dan waktu regenerasi disetel 20 menit (1200 detik).
- **When** 40 menit berlalu sejak pengurangan terakhir dan aplikasi dibuka.
- **Then** sistem mengkalkulasi penambahan 2 nyawa dan memperbarui saldo menjadi 5/5.

### Skenario 2: Mengisi Ulang Nyawa dengan Koin (V1 Tanpa Iklan)
- **Given** pemain memiliki 0 nyawa dan saldo 100 Koin.
- **When** pemain menekan tombol "Gunakan 50 Koin".
- **Then** saldo koin berkurang menjadi 50, saldo nyawa terisi penuh menjadi 5/5, modal dialog tertutup, dan tidak ada tawaran/iklan yang dimuat.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** 5 nyawa, berkurang jika salah, regenerasi, dan pengisian via koin.
- **Proposed Staging:**
  - *Versi 1 (MVP Rilis):* Sistem nyawa 100% offline, regenerasi waktu dan isi ulang koin. Bebas iklan.
  - *Versi 2 (Roadmap):* Penambahan opsi isi ulang via AdMob Rewarded Ads.
  - *Future:* Item "Nyawa Tanpa Batas selama 30 Menit".

## 9. Unresolved Decisions (Usulan Terbuka)
- **Durasi Regenerasi Nyawa:** Apakah 15 menit atau 20 menit per nyawa? (*Usulan:* 20 menit per nyawa untuk menyeimbangkan retensi sesi harian).
