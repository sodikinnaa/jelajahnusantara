# PRD: Content, Brand & Config Bootstrap (Non-Visual)

## 1. Tujuan Fitur
Menjadi orkestrator inisialisasi aplikasi (*Game Factory*) saat pertama kali dijalankan di layar Splash. Bertanggung jawab membaca build flavor yang aktif, memvalidasi dan memuat Content Pack serta Brand Pack berbasis JSON, mengonfigurasi Dependency Injection (Riverpod), memvalidasi integritas skema (mencegah *broken reference*), dan mengarahkan pengguna ke layar yang sesuai.

> [!NOTE]
> Fitur ini adalah modul arsitektur inti backend-aplikasi (Non-Visual), bertanggung jawab atas prinsip dasar: **"Build the engine once. Create the content many times."**
> **Keputusan Final V1:** Versi 1 menetapkan `"adsEnabled": false`. Pemuatan berkas konfigurasi iklan (`ads.json`) dan inisialisasi AdMob ditiadakan pada V1.

## 2. Alur Sistem Konkret (System Flow)
```mermaid
flowchart TD
    Start[App Start / main.dart] --> ReadFlavor[Baca Build Flavor Aktif: e.g. history]
    ReadFlavor --> LoadConfig[Muat game_config.json]
    LoadConfig --> ValidateSchema[Validasi JSON Schema & Broken References]
    ValidateSchema --> InitDB[Inisialisasi Drift SQLite Database]
    InitDB --> CheckOnboarding{Onboarding Selesai?}
    CheckOnboarding -- Belum --> RouteOnboarding[go_router: /onboarding]
    CheckOnboarding -- Sudah --> RouteHome[go_router: /home]
```

## 3. Aturan & Invariants
- **Invariant 1:** Core engine DILARANG KERAS memuat kode logika kondisional spesifik nama game (DILARANG: `if (flavor == "history")`). Seluruh variasi produk harus digerakkan murni oleh berkas konfigurasi (`FlavorConfig`).
- **Invariant 2:** **Validasi Broken Reference:** Jika berkas JSON memiliki relasi rusak (misal `levels.json` merujuk ke `lessonId` yang tidak eksis di `lessons.json`), proses inisialisasi WAJIB melemparkan error validasi pada mode debug agar developer segera memperbaikinya sebelum dirilis.
- **Invariant 3:** Versi konten dan skema wajib memiliki nomor versi eksplisit (`contentVersion` dan `schemaVersion`) untuk memfasilitasi migrasi data masa depan.
- **Invariant 4 (V1 Tanpa Iklan):** Pada V1, bootstrap DILARANG memanggil inisialisasi SDK Google Mobile Ads atau memuat konfigurasi iklan.

## 4. Data Contract (Fields & Relasi Nyata)

### Master Game Config: `game_config.json` (V1 Release)
```json
{
  "gameId": "history_id",
  "appName": "Jelajah Nusantara",
  "contentPack": "history_id",
  "brandPack": "history",
  "contentVersion": 1,
  "schemaVersion": "1.0.0",
  "currencyName": "Koin",
  "xpEnabled": true,
  "livesEnabled": true,
  "streakEnabled": true,
  "achievementEnabled": true,
  "dailyChallengeEnabled": true,
  "adsEnabled": false
}
```

### Brand Pack Theme: `brands/history/theme.json`
```json
{
  "primaryColor": "#8B4513",
  "accentColor": "#FFD700",
  "backgroundColor": "#F5F5DC",
  "fontFamily": "Poppins",
  "mascotImage": "assets/brands/history/images/mascot.webp"
}
```

## 5. Edge Cases
- **Berkas `config.json` corrupt atau sintaks JSON tidak valid:** Tangani error saat parsing dan tampilkan layar darurat `FatalBootstrapErrorView` alih-alih crash layar putih.
- **Tipe soal di dalam `questions.json` tidak didukung oleh versi engine saat ini:** Validator menandai level yang bersangkutan sebagai tidak kompatibel / diblokir (*block affected level*) dan memunculkan peringatan pembaruan diperlukan; DILARANG melewati (*skip*) soal diam-diam karena dapat merusak denominator skor, kelulusan, dan reward.

## 6. Dependency
- `FlavorConfig` (membaca dart define atau build flavor).
- `AssetBundle` (membaca berkas JSON dari asset pack).
- `AppDatabase` (inisialisasi koneksi SQLite).
- `go_router` (pengalihan rute awal).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Startup Sukses untuk Flavor Sejarah V1 (Tanpa Iklan)
- **Given** aplikasi dikompilasi dengan flavor `history` dan `"adsEnabled": false`.
- **When** `AppBootstrap.init()` dieksekusi saat peluncuran.
- **Then** tema sejarah dimuat, database diinisialisasi, modul iklan tidak diinisialisasi, dan navigasi berhasil membuka `/home` dalam waktu kurang dari 2 detik.

### Skenario 2: Deteksi Broken Reference pada Konten
- **Given** berkas `levels.json` sengaja dikonfigurasi merujuk ke `lesson_non_existent`.
- **When** `SchemaValidator.validate()` dijalankan.
- **Then** validator melemparkan `BrokenReferenceException` yang mendeskripsikan secara spesifik letak ketidaksesuaian ID.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Game Factory yang memisahkan Core Engine, Content Pack, Brand Pack, dan Build Flavor.
- **Proposed Staging:**
  - *Versi 1 (MVP Rilis):* Bootstrap statis berbasis berkas JSON lokal, `adsEnabled = false`.
  - *Versi 2 (Roadmap):* Pemuatan `ads.json` opsional dan bootstrap AdMob SDK.
  - *Fase 3:* Sistem Content Builder / Web Admin untuk ekspor pack secara otomatis.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Maksimal Batas Waktu Splash Screen:** Berapa detik batas waktu inisialisasi di Splash Screen? (*Usulan:* Maksimal 2,0 detik agar pengalaman membuka aplikasi terasa cepat dan responsif).
