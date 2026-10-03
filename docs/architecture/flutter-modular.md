# Arsitektur Konsep: EduQuest Engine (Flutter Modular)

> [!NOTE]
> Dokumen ini adalah spesifikasi arsitektur usulan (*proposed architecture*) untuk implementasi EduQuest Engine. Engine ini menjamin pemisahan penuh antara logika game generic (*core engine*) dan konten pembelajaran (*content pack*).

---

## 1. Concrete Project Folder Tree: Domain Interfaces vs Data Adapters & DI

Struktur direktori Flutter berikut memisahkan antara layer **Domain** (antarmuka murni/use cases), **Data** (adapters/implementasi SQLite & JSON), **Presentation** (UI & State Riverpod), dan **App/Bootstrap** (DI & Routing).

```text
lib/
├── app/                                    # Boundary aplikasi terluar
│   ├── bootstrap/
│   │   ├── app_bootstrap.dart             # Orchestrator startup aplikasi
│   │   ├── flavor_config.dart             # Model konfigurasi build flavor
│   │   └── asset_bundle_resolver.dart     # Resolusi path aset per flavor
│   ├── di/
│   │   ├── service_locator.dart           # Riverpod ProviderContainer & overrides
│   │   └── persistence_providers.dart     # Drift DB & SharedPreferences providers
│   ├── router/
│   │   ├── app_router.dart                # go_router declarative routes
│   │   └── route_guards.dart              # Guard onboarding & level lock
│   └── app.dart                           # Root MaterialApp.router widget
│
├── core/                                   # Shared kernel & adapters generik
│   ├── error/
│   │   ├── failures.dart                  # Domain Failure classes
│   │   └── exceptions.dart                # Content/Parser exceptions
│   ├── network/
│   │   └── network_info.dart              # Konektivitas cek (opsional/ads)
│   ├── audio/
│   │   ├── audio_player_interface.dart    # Domain interface audio
│   │   └── just_audio_adapter.dart        # Implementasi adapter audio
│   └── theme/
│       ├── brand_theme.dart               # Ekstraksi dynamic theme dari brand_pack
│       └── app_typography.dart
│
├── domain/                                 # Domain Layer: Pure Dart (No Flutter UI/Drift)
│   ├── interfaces/
│   │   ├── i_content_repository.dart      # Interface parser & validator JSON konten
│   │   ├── i_progress_repository.dart     # Interface penyimpanan progres pemain
│   │   ├── i_reward_ledger_repository.dart# Interface pencatatan transaksi reward
│   │   ├── i_lives_repository.dart        # Interface status & timer nyawa
│   │   └── i_ads_service.dart             # Interface pemanggilan iklan (Future V2 / No-Op stub V1)
│   ├── models/
│   │   ├── chapter.dart                   # Entity Chapter
│   │   ├── level.dart                     # Entity Level
│   │   ├── lesson.dart                    # Entity Lesson materi
│   │   ├── question.dart                  # Base entity Quiz Question
│   │   ├── reward_transaction.dart        # Entity transaksi ledger reward
│   │   └── player_progress.dart           # Entity progres pemain
│   └── usecases/
│       ├── validate_content_schema_usecase.dart # Validasi integritas JSON
│       ├── submit_quiz_answer_usecase.dart      # Kalkulasi skor & nyawa
│       ├── complete_level_usecase.dart          # Eksekusi atomik reward & unlock
│       ├── regenerate_lives_usecase.dart        # Kalkulasi regenerasi nyawa
│       └── process_daily_streak_usecase.dart    # Validasi streak kalender
│
├── data/                                   # Data Layer: Implementasi Adapters & Storage
│   ├── local/
│   │   ├── drift/
│   │   │   ├── app_database.dart          # Drift SQLite database definition
│   │   │   ├── tables/
│   │   │   │   ├── player_progress_table.dart
│   │   │   │   ├── level_progress_table.dart
│   │   │   │   ├── reward_ledger_table.dart     # Unique ledger transactions
│   │   │   │   ├── achievement_progress_table.dart
│   │   │   │   └── lives_timer_table.dart
│   │   │   └── daos/
│   │   │       ├── progress_dao.dart
│   │   │       └── reward_ledger_dao.dart
│   │   └── prefs/
│   │       └── shared_prefs_storage.dart  # Key-value untuk settings ringan
│   ├── content/
│   │   ├── content_pack_loader.dart       # AssetBundle reader
│   │   ├── schema_validator.dart          # JSON Schema & Reference validator
│   │   └── dtos/
│   │       ├── chapter_dto.dart
│   │       ├── level_dto.dart
│   │       ├── lesson_dto.dart
│   │       └── question_dto.dart
│   └── repositories/
│       ├── content_repository_impl.dart   # Implementasi IContentRepository
│       ├── progress_repository_impl.dart  # Implementasi IProgressRepository
│       └── reward_ledger_repository_impl.dart
│
├── presentation/                           # UI & State Management (Flutter + Riverpod)
│   ├── common_widgets/
│   │   ├── custom_button.dart
│   │   ├── progress_bar.dart
│   │   └── state_views.dart               # ErrorView, LoadingView
│   └── features/
│       ├── onboarding/
│       │   ├── controllers/onboarding_controller.dart
│       │   └── views/onboarding_view.dart
│       ├── home/
│       │   ├── controllers/home_controller.dart
│       │   └── views/home_view.dart
│       ├── chapter_navigation/
│       │   ├── controllers/chapter_controller.dart
│       │   └── views/chapter_map_view.dart
│       ├── lesson/
│       │   ├── controllers/lesson_controller.dart
│       │   └── views/lesson_view.dart
│       ├── quiz/
│       │   ├── controllers/quiz_controller.dart
│       │   ├── handlers/                  # Extensible Generic Quiz Handlers
│       │   │   ├── quiz_handler_base.dart
│       │   │   ├── mcq_quiz_handler.dart
│       │   │   └── true_false_quiz_handler.dart
│       │   └── views/
│       │       ├── quiz_view.dart
│       │       └── widgets/feedback_bottom_sheet.dart
│       ├── result/
│       │   ├── controllers/result_controller.dart
│       │   └── views/result_view.dart
│       ├── profile/
│       │   ├── controllers/profile_controller.dart
│       │   └── views/profile_view.dart
│       ├── settings/
│       │   ├── controllers/settings_controller.dart
│       │   └── views/settings_view.dart
│       └── ... (lives, streak, achievement, daily_challenge)
│
└── main.dart                               # Entry point sederhana meneruskan ke bootstrap
```

---

## 2. Dependency Graph & Arsitektur Boundaries

```mermaid
flowchart TD
    subgraph Presentation_Layer["Presentation Layer (Flutter + Riverpod)"]
        UI["Widgets & Views (e.g. QuizView, HomeView)"]
        Controller["State Notifiers / Controllers (Riverpod)"]
    end

    subgraph Domain_Layer["Domain Layer (Pure Dart)"]
        UseCases["Use Cases (e.g. CompleteLevelUseCase)"]
        Interfaces["Repository Interfaces (e.g. IRewardLedger)"]
        Entities["Domain Models & Invariants"]
    end

    subgraph Data_Layer["Data Layer (Drift, JSON, Adapters)"]
        RepoImpl["Repository Implementations"]
        SchemaValidator["Content Schema & Ref Validator"]
        DriftDB["Drift SQLite Database (Tables & DAOs)"]
        AssetLoader["Content Pack AssetBundle (JSON)"]
    end

    subgraph App_Layer["App / Bootstrap Layer"]
        Bootstrap["AppBootstrap & FlavorConfig"]
        Router["go_router (Declarative Routes)"]
        DI["ProviderContainer / Dependency Injection"]
    end

    UI --> Controller
    Controller --> UseCases
    UseCases --> Interfaces
    UseCases --> Entities
    RepoImpl -.-> Interfaces
    RepoImpl --> DriftDB
    RepoImpl --> SchemaValidator
    SchemaValidator --> AssetLoader
    Bootstrap --> DI
    Bootstrap --> RepoImpl
    Router --> UI
```

---

## 3. Generic Quiz Handlers & Content Schema Validation

### Generic Quiz Handlers
Quiz Engine tidak boleh melakukan *hardcode* tipe soal di dalam widget. Gunakan pola *Strategy / Polymorphic Handlers*:
- `QuizHandlerBase`: Mendefinisikan antarmuka `renderQuestion(Question q)`, `validateAnswer(dynamic userSelection)`, dan `calculateXP(bool isCorrect)`.
- `MCQQuizHandler`: Menangani 4 pilihan ganda teks/gambar dengan identifier opsi yang stabil (`option_id`).
- `TrueFalseQuizHandler`: Menangani 2 opsi biner (`true`/`false`).
- *Extensibility:* Penambahan tipe kuis masa depan (misal: *Image Choice*, *Fill-in-the-blank*, *Matching*) cukup membuat handler baru yang mengimplementasikan `QuizHandlerBase` dan mendaftarkannya pada `QuizHandlerFactory` tanpa merombak layar `QuizView`.

### Content Schema & Versioning
Setiap Content Pack wajib memiliki `config.json` dengan deklarasi:
```json
{
  "contentPackId": "history_id",
  "contentVersion": 1,
  "schemaVersion": "1.0.0",
  "minEngineVersion": "1.0.0"
}
```
**Aturan Validasi Schema:**
1. **Broken-Reference Validation:** Saat startup, `SchemaValidator` memeriksa seluruh referensi:
   - Setiap `chapterId` di `levels.json` harus eksis di `chapters.json`.
   - Setiap `lessonId` di `levels.json` harus eksis di `lessons.json`.
   - Setiap `questionId` di `levels.json` harus eksis di `questions.json`.
2. **Unknown-Type Graceful Degradation:** Jika soal menggunakan tipe yang belum didukung, tandai level tidak kompatibel dan tampilkan pesan pembaruan diperlukan tanpa crash. Jangan menghapus atau melewati soal: denominator skor, kelulusan, dan reward tidak boleh berubah diam-diam. Progres lama tetap dipertahankan.
3. **Stable IDs & Option IDs:** Opsi jawaban DILARANG mengandalkan *array index* numerik `0, 1, 2, 3`. Setiap pilihan wajib memiliki ID unik alfanumerik (`optionId: "opt_soekarno"`). Hal ini mencegah salah koreksi jika susunan jawaban diacak (*shuffled*).

---

## 4. Unique Reward Ledger & Atomic Transaction

### Masalah Desain Sebelumnya
Pendekatan lama yang hanya menggunakan boolean `reward_claimed_for_level_X` cacat karena keputusan mengenai *Reward Replay* (apakah main ulang dapat XP/Koin) masih berstatus *unresolved*.

### Solusi Usulan: Reward Transaction Ledger Table
Gunakan tabel transaksi `reward_ledger` berbasis *append-only* dengan *unique idempotency key*:

```sql
CREATE TABLE reward_ledger (
    transaction_id TEXT PRIMARY KEY,
    idempotency_key TEXT UNIQUE NOT NULL, -- {game_id}:{persisted_session_id}:{reward_kind}; stabil saat retry
    source_type TEXT NOT NULL,           -- 'level_first_clear', 'level_replay', 'daily_challenge', 'streak_day_X'
    xp_amount INTEGER NOT NULL,
    coin_amount INTEGER NOT NULL,
    created_at INTEGER NOT NULL
);
```

### Atomic Completion / Claim / Unlock
Session ID dibuat dan dipersistenkan sebelum kuis dimulai. Retry penyelesaian memakai ID yang sama, bukan timestamp baru; sesi replay baru memakai ID baru dan tetap tunduk pada kebijakan replay yang belum disetujui. Domain menyediakan satu operasi completion atomik; jangan menjalankan transaksi terpisah per repository. Handler UI hanya merender: validasi jawaban dan kalkulasi reward berada pada domain Pure Dart.

Penyelesaian level dan klaim reward dieksekusi dalam **satu transaksi database SQLite tunggal** (`database.transaction(...)`):
1. Insert / Update status `level_progress` untuk level saat ini (misal `stars: 3, is_completed: true`).
2. Update level berikutnya menjadi `is_unlocked: true`.
3. Insert record ke `reward_ledger` dengan `idempotency_key`. Jika terjadi duplikasi akibat *double-tap* atau *app kill*, transaksi SQLite akan menolak (*rollback*) sehingga koin/XP tidak akan digandakan.
4. Update saldo total pemain di tabel `player_progress`.

---

## 5. Migration & Progress Lifecycle (Non-Destructive)

Ketika aplikasi di-update melalui Play Store (misal penambahan Chapter 2 atau perbaikan teks soal):
- **Non-Destructive Database Migration:** Drift `MigrationStrategy` diatur untuk mempertahankan data progres pengguna. Modifikasi schema hanya menambah kolom baru (`customStatement('ALTER TABLE ...')`) dengan nilai default yang aman.
- **Content Synchronization on Startup:** `AppBootstrap` memeriksa `contentVersion`. Jika versi konten baru, progres level lama tetap dipertahankan berdasarkan `stable_id` masing-masing level, bukan berdasarkan urutan baris.

---

## 6. Keterbatasan Waktu Offline (Device Clock Limitation)

> [!WARNING]
> Aplikasi offline murni tidak dapat memiliki proteksi anti-manipulasi waktu yang sempurna (*foolproof*) tanpa koneksi server otoritatif.

- **Karakteristik Monotonic Clock:** Android `SystemClock.elapsedRealtime()` (monotonic clock) akan ter-reset menjadi 0 setiap kali ponsel di-restart (*device reboot*). Oleh karena itu, monotonic clock tidak bisa dijadikan acuan absolut jangka panjang saat aplikasi mati.
- **Strategi Mitigasi Offline:**
  1. Catat `last_known_wall_clock` (berdasarkan `DateTime.now().millisecondsSinceEpoch`) setiap kali event game terjadi dan simpan ke database lokal.
  2. Saat aplikasi dibuka kembali, jika waktu perangkat saat ini < `last_known_wall_clock`, sistem mendeteksi terjadinya *Time Rollback* (pengguna memundurkan jam HP).
  3. Konsekuensi deteksi: Timer regenerasi nyawa dan klaim streak dibekukan sementara hingga waktu jam perangkat melewati `last_known_wall_clock`.
  4. Jika di masa depan terdapat koneksi internet opsional (cth: sinkronisasi konten V2), sinkronisasi waktu ringan via NTP/HTTP Header (`Date: ...`) dapat digunakan untuk mengoreksi drift jam lokal.

---

## 7. Native Flavor Identity & Per-Flavor Asset Bundling

### Native Identity Setup
Setiap produk didistribusikan secara terpisah dengan identitas native masing-masing pada konfigurasi Android Gradle (`android/app/build.gradle`):
- **Flavor `history`:**
  - `applicationId`: `com.company.jelajahnusantara`
  - `manifestPlaceholders`: `[appName: "Jelajah Nusantara"]` *(V1 tanpa admobAppId)*
  - Native Icon: `android/app/src/history/res/mipmap-*`
- **Flavor `cooking`:**
  - `applicationId`: `com.company.cookingquest`
  - `manifestPlaceholders`: `[appName: "Cooking Quest"]` *(V1 tanpa admobAppId)*
  - Native Icon: `android/app/src/cooking/res/mipmap-*`

### AdMob App ID & Ad Units Config (Rencana V2 Roadmap)
- **Keputusan Final V1:** Versi 1 dirilis **100% TANPA IKLAN** (`adsEnabled: false`). Build V1 tidak menyertakan SDK Google Mobile Ads, tidak memerlukan `com.google.android.gms.ads.APPLICATION_ID` di AndroidManifest, dan tidak memuat file `ads.json`.
- **Rencana V2 Roadmap:** Pada Versi 2, placeholder `${admobAppId}` akan ditambahkan ke `manifestPlaceholders` per-flavor, dan unit ID iklan (Banner, Interstitial, Rewarded) disimpan terpisah pada `assets/configs/{flavor}_ads.json`.

### Filtered Asset Bundling di pubspec.yaml
- **DILARANG** menggunakan mekanisme shared mutable folder `current_build/` yang rentan kesalahan kompilasi.
- **Mekanisme yang Diusulkan:**
  1. Manfaatkan fitur *Flavor-Specific Assets* pada Flutter SDK modern jika didukung (deklarasi aset bersyarat per flavor).
  2. Alternatif CI/CD yang stabil: Menggunakan *Pre-build Script* (`scripts/prepare_flavor_assets.sh <flavor>`) yang secara otomatis memfilter dan menyusun daftar aset yang relevan di dalam file `pubspec.yaml` sebelum perintah `flutter build appbundle --flavor <flavor>` dieksekusi.

---

## 8. Distribusi AAB (Android App Bundle) & Prosedur Testing

> [!IMPORTANT]
> Berkas `.aab` (Android App Bundle) adalah format publikasi Play Store dan **TIDAK BISA diinstal secara langsung** ke perangkat Android fisik tanpa pemrosesan.

### Prosedur Validasi & Testing Build
1. **Testing Internal Play Store (Rekomendasi Utama):** Unggah berkas `.aab` ke Google Play Console pada jalur *Internal Testing Track*. Google Play akan secara otomatis menguji kompatibilitas dan mengonversinya menjadi Dynamic Split APK untuk perangkat tester.
2. **Testing Lokal Menggunakan `bundletool`:**
   Untuk menginstal berkas `.aab` secara langsung di perangkat pengujian lokal:
   ```bash
   # 1. Konversi AAB menjadi APK Set (.apks)
   bundletool build-apks --bundle=build/app/outputs/bundle/historyRelease/app-history-release.aab \
     --output=build/app/outputs/bundle/historyRelease/app.apks --mode=universal

   # 2. Instal APK universal ke HP pengujian yang terhubung via ADB
   bundletool install-apks --apks=build/app/outputs/bundle/historyRelease/app.apks
   ```
3. **Build APK Pengujian Mandiri:**
   Untuk pengujian cepat developer tanpa bundletool:
   ```bash
   flutter build apk --flavor history --release
   ```

---

## 9. Matriks Tes Dua Content Packs (Tanpa Mengubah Core Engine)

Pengujian ini membuktikan bahwa EduQuest Engine benar-benar reusable.

| Skenario Pengujian | Pack 1: *Jelajah Nusantara* (`history_id`) | Pack 2: *Cooking Quest* (`cooking_pack`) | Kriteria Keberhasilan (Core Engine Tidak Berubah) |
|---|---|---|---|
| **Build & Co-existence** | `com.company.jelajahnusantara` | `com.company.cookingquest` | Kedua aplikasi dapat terinstal bersamaan di satu HP tanpa menimpa data satu sama lain. |
| **Parsing Lesson** | Memuat teks Proklamasi & gambar candi | Memuat teks Teknik Menumis & gambar wajan | Engine membaca schema JSON yang sama dan menampilkan konten dengan benar. |
| **Generic Quiz Execution** | Soal MCQ Sejarah (4 opsi teks) | Soal True/False Memasak (2 opsi) | Strategy pattern quiz handler menampilkan UI sesuai `type` soal tanpa error. |
| **Brand Pack & Theming** | Tema warna Cokelat Emas & Maskot Petualang | Tema warna Oranye Hijau & Maskot Koki | `BrandTheme` membaca konfigurasi palet warna dari masing-masing brand pack. |
| **Monetization Isolation (V2)** | Rencana V2: Ad Unit Sejarah | Rencana V2: Ad Unit Memasak | Pada V1: Keduanya 100% ad-free (`adsEnabled: false`). Pada V2: Pendapatan iklan terisolasi per flavor. |
| **Offline Persistence** | SQLite database `jelajah.db` | SQLite database `cooking.db` | Progres tersimpan secara mandiri dan tidak bercampur. |
