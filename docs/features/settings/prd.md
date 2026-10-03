# PRD: Pengaturan & Kontrol Audio

## 1. Tujuan Fitur
Menyediakan antarmuka bagi pengguna untuk mengonfigurasi preferensi sistem: toggle audio efek suara (SFX), toggle musik latar (BGM), toggle getaran (*haptics*), informasi versi konten dan versi aplikasi, lisensi pihak ketiga / atribusi aset, serta fungsi darurat reset data permainan lokal (*Danger Zone*).

## 2. User Flow Konkret
1. Pengguna menekan ikon roda gigi Pengaturan pada layar Home.
2. Router membuka rute `/settings`.
3. Pengguna disajikan opsi pengaturan:
   - **Suara Efek (SFX):** Switch ON/OFF (mengontrol suara klik, benar, salah).
   - **Musik Latar (BGM):** Switch ON/OFF (mengontrol instrumen gamelan/nusantara).
   - **Getaran (Haptics):** Switch ON/OFF (mengontrol getaran getar saat salah jawab).
   - **Tentang Aplikasi:** Menampilkan nama aplikasi "Jelajah Nusantara", versi engine (v1.0.0), dan versi konten (v1).
   - **Atribusi & Lisensi:** Menampilkan daftar kredit sumber sejarah dan lisensi CC aset.
   - **Hapus Data Permainan (Reset):** Tombol merah di bagian bawah.
4. Pengguna menekan switch SFX dari ON ke OFF:
   - Nilai tersimpan langsung ke `SharedPreferences`.
   - Audio controller langsung membisukan saluran efek suara seketika.
5. Pengguna menekan tombol "Hapus Data Permainan":
   - Dialog peringatan konfirmasi muncul: "Apakah kamu yakin ingin menghapus seluruh progres? Tindakan ini tidak dapat dibatalkan."
   - Pengguna menekan "Konfirmasi Hapus": Seluruh tabel Drift SQLite di-reset ke nilai default pabrik, dan aplikasi diarahkan kembali ke `/onboarding`.

## 3. Aturan & Invariants
- **Invariant 1:** Nilai preferensi audio dan getaran wajib persisten di `SharedPreferences` dan langsung diterapkan tanpa perlu me-restart aplikasi.
- **Invariant 2:** Tindakan Hapus Data Permainan WAJIB meminta konfirmasi dialog eksplisit (*double confirmation*) untuk mencegah ketidaksengajaan.

## 4. Data Contract (Fields & Relasi Nyata)

### SharedPreferences Keys
```text
key: "pref_sound_fx" -> bool (default: true)
key: "pref_bgm" -> bool (default: true)
key: "pref_haptics" -> bool (default: true)
```

## 5. Edge Cases
- **Hardware audio perangkat mengalami error:** Tangani exception pada implementasi `AudioPlayerInterface` agar kegagalan memutar audio tidak menghentikan gameplay kuis.
- **Pengguna melakukan reset data saat ada proses write di latar belakang:** Kunci mutex database sebelum menjalankan `database.clearAllTables()`.

## 6. Dependency
- `SharedPreferences`.
- `AudioPlayerInterface` (`JustAudioAdapter`).
- `AppDatabase` (metode `clearAllTables`).
- `go_router`.

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Menonaktifkan Suara Efek
- **Given** preferensi SFX bernilai `true`.
- **When** pengguna mematikan switch SFX di Pengaturan.
- **Then** nilai `pref_sound_fx` di SharedPreferences berubah menjadi `false`, dan saat kuis dijawab benar, tidak ada suara yang diputar.

### Skenario 2: Konfirmasi Reset Data Permainan
- **Given** pengguna telah mencapai Level 5.
- **When** pengguna menekan "Hapus Data" dan mengonfirmasi pada dialog pop-up.
- **Then** seluruh tabel SQLite terhapus, flag `onboarding_completed` di-reset ke `false`, dan rute berpindah ke `/onboarding`.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Pengaturan audio, getaran, reset data, dan tentang aplikasi.
- **Proposed Staging:**
  - *Fase 1 (MVP):* Pengaturan lokal lengkap.
  - *Future:* Pilihan ukuran font (*Font Scale Accessibility*) dan mode kontras tinggi.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Tingkat Volume Terpisah:** Apakah memerlukan *slider volume* 0–100% atau cukup switch biner ON/OFF? (*Usulan:* Switch ON/OFF sudah sangat memadai untuk MVP).
