# Status Implementasi — EduQuest / Jelajah Nusantara Flutter V1

Tanggal: 2026-10-02. Lokasi proyek: `/home/dev/workspace/sodikin/game` (bukan repo git mandiri; **tidak ada** git init/commit/push/stage).

## 1. Ringkasan
Aplikasi Flutter modular V1 (**tanpa iklan**) dapat dimainkan end-to-end:
splash → onboarding/profil lokal → home → peta chapter/level → lesson → kuis (MCQ & Benar/Salah + feedback) → result (XP/koin/player level/bintang/unlock) →
nyawa (regenerasi + isi ulang koin, bisa dimatikan) → streak harian → pencapaian (klaim sekali) → tantangan harian → profil → pengaturan/audio/reset.
Konten: 1 chapter, 10 level, 30 soal (20 MCQ + 10 B/S), 7 achievement — status `needs_human_review`.

## 2. Bukti perintah (hasil nyata, dijalankan oleh parent setelah integrasi & perbaikan review)

| Perintah | Hasil |
|---|---|
| `flutter pub get` | Sukses. riverpod 3.3.2, go_router 16.3.0, drift 2.31.0, drift_flutter 0.2.8, sqlite3 2.9.4, shared_preferences 2.5.5, audioplayers 6.7.1. **Tidak ada google_mobile_ads.** |
| `dart format --output=none --set-exit-if-changed lib test` | `Formatted 89 files (0 changed)` — exit 0 |
| `flutter analyze` | `No issues found!` |
| `flutter test` | `+195 ~1: All tests passed` (1 di-skip = capture screenshot opt-in). **Diperbarui di §9: `+197 ~1 -1`** (gagal: sqlite3.wasm hilang) |
| `flutter test test/app/journey_test.dart` | 1/1 lulus (journey nyata, lihat §4) |
| `flutter build web --release` | `✓ Built build/web` (peringatan font CupertinoIcons tidak relevan: tidak ada kode yang memakainya) |
| `flutter test test/visual --dart-define=CAPTURE_SCREENSHOTS=true` | 1/1 lulus, 11 PNG ditulis |
| `flutter build apk --flavor history --release` | **GAGAL: `[!] No Android SDK found. Try setting the ANDROID_HOME environment variable.`** |
| `flutter doctor -v` | Android toolchain ✗ (SDK tidak ada), Chrome ✗, Linux toolchain ✗ (clang/cmake/ninja/pkg-config tidak ada) |

Catatan efek samping: `flutter build apk` sempat mengunduh artefak engine Android ke cache SDK Flutter (`~/.local/share/flutter/bin/cache`) sebelum gagal. Tidak ada file SDK lain yang diubah.

## 3. Artefak
- Web build: `/home/dev/workspace/sodikin/game/build/web/` (berisi `index.html`, `main.dart.js`, content pack history_id, 6 MP3).
- Render layar (flutter_test engine, 390×844, font Roboto SDK, engine & SQLite nyata): `/home/dev/workspace/sodikin/game/build/screenshots/01_splash.png` … `11_settings.png`.
- APK/AAB: **tidak ada** (blocker Android SDK).

## 4. Cakupan pengujian (ringkas)
- **Journey nyata** (`test/app/journey_test.dart`): GameBootstrap + aset history_id + SQLite file + router/layar nyata di 360×740: onboarding → home → lesson → kuis (3 benar via UI) → "Level Selesai!"; verifikasi DB: 70 XP, 70 koin, level 2 terbuka, level 3 terkunci; `completeSession` ulang → `alreadyApplied` tanpa saldo ganda; tutup DB → bootstrap ulang file yang sama → progres tetap, onboarding dilewati.
- **Domain/data** (97 + 3 regresi): parser (JSON rusak, ads diaktifkan ditolak, broken ref non-strict/strict, opsi rusak, tipe soal tak dikenal memblokir level terdampak saja, soal diulang dalam satu level, siklus unlock, criteria tak dikenal), paket nyata history_id dimuat strict, paket kedua `test/fixtures/content/cooking_demo` dijalankan engine yang sama (hanya uji, bukan rilis), first clear/replay/gagal, idempoten complete (termasuk setelah restart DB file), **rollback transaksi** (fault injection setelah insert ledger → tanpa state parsial), submit ganda tidak memotong nyawa dua kali, nyawa nonaktif, 0 nyawa: kuis diblokir tetapi lesson terbaca, regenerasi 40 menit = +2, rollback jam membekukan regenerasi, isi ulang koin atomik & koin kurang, streak (hari sama/berikutnya/bolong, batas 23:59→00:01), milestone sekali, daily challenge deterministik per tanggal + klaim sekali + tidak memakai nyawa + key tanggal mulai, achievement klaim sekali, aturan nickname, update konten mempertahankan progres via ID stabil, 70% ≠ 2/3.
- **Presentation** (89): onboarding+validasi, guard router, home (hati tersembunyi bila nyawa nonaktif), lesson 0 nyawa + dialog tanpa teks iklan, feedback benar/salah & input terkunci, nyawa habis di tengah kuis, level terblokir, pin terkunci, result & level-up, klaim double-tap → 1 panggilan, daily selesai, settings persist & reset terkonfirmasi, **overflow 16 state layar × 4 ukuran (320×640, 360×740, 390×844, 412×915)**.
- **Guard tanpa iklan** (`test/app/no_ads_guard_test.dart`, 5): pubspec/lock, sumber Dart, AndroidManifest, config `adsEnabled:false`, tanpa CTA tonton iklan.

TDD: worker melaporkan RED→GREEN (mis. loader "MapContentSource isn't defined" → 20/20; engine "default_engine.dart missing" lalu 1 gagal "Unknown level 'ghost'" sinkron → 35/35; presentation `+0 -8` → `+86 -3` → `+89`). Jujur: journey test parent dan 3 tes regresi pasca-review ditulis **setelah** implementasi/perbaikan (tidak ada fase RED terekam).

## 5. Subagent (bukti dispatch & kepemilikan)
Model runtime parent: **claude-opus-5-5** (dari system prompt runtime). Subagent dipanggil via Agent tool dengan `model: opus`.

| Worker | Kepemilikan | Hasil |
|---|---|---|
| Domain/data (general-purpose) | `lib/domain/**`, `lib/data/**`, `test/domain`, `test/data`, `test/fixtures` | Dihentikan batas runtime 600 detik di sesi awal, dilanjutkan via SendMessage (konteks sama); selesai 97/97 |
| UI/presentation (general-purpose) | `lib/presentation/**`, `lib/app/app.dart`, `lib/app/router/**`, `test/presentation` | Sama: dihentikan lalu dilanjutkan; selesai 89/89 |
| Reviewer independen read-only (general-purpose) | hanya baca | 0 HIGH, 3 MEDIUM, 6 LOW |

Parent: pubspec, scaffold, kontrak (`engine_api.dart`, `game_config.dart`, `content.dart`), `lib/core/**`, bootstrap/DI/`main.dart`, content pack & brand pack, Android flavor, journey/no-ads/visual test, integrasi, perbaikan review.

### Temuan review & tindak lanjut
| # | Temuan | Status |
|---|---|---|
| M1 | Nyawa habis pada soal TERAKHIR membatalkan percobaan yang sudah terjawab semua | **Diperbaiki** (`default_engine.dart`), tes regresi |
| M2 | Question id ganda dalam satu level tidak terdeteksi → level tak bisa diselesaikan | **Diperbaiki** (loader: `duplicate_id`, level diblokir), tes |
| M3 | Cast `ChoiceQuestion` di engine bisa crash bila handler baru menghasilkan subtipe lain | **Diperbaiki** (level diblokir `unsupported_question_type`, bukan skip) |
| L4 | "Lanjutkan" bisa menunjuk level terblokir; level setelah level terblokir terkunci selamanya | Sebagian: Continue melewati level terblokir. Kebijakan unlock melewati level terblokir = **keputusan produk tertunda** |
| L5 | Siklus `unlockRequirement` tidak terdeteksi | **Diperbaiki** + tes |
| L6 | Dialog level terblokir selalu bilang "jenis soal tak didukung" | **Diperbaiki** (pesan sesuai `block.code`) |
| L7 | `nextLevelId` berdasar urutan, bukan level yang dibuka | **Diperbaiki** (utamakan level dependen) |
| L8 | Daily/streak memakai tanggal perangkat mentah (manipulasi jam) | Didokumentasikan (lihat §7); tidak diperbaiki |
| L9 | `updatedAt` di store memakai `DateTime.now()` bukan Clock | Belum diperbaiki (hanya timestamp audit, tidak memengaruhi logika) |

## 6. Keputusan produk yang MASIH TERTUNDA (nilai demo sementara, configurable di `assets/content/history_id/config.json` → `policy`, `status: provisional_demo`, label tampil di Home & Pengaturan)
1. Ambang lulus/unlock — demo rasio **2/3** (bukan 70%; 70% pada 3 soal = 3 benar; diuji).
2. Bintang — demo 3★=100%, 2★≥2/3, 1★≥1/3.
3. Hadiah main ulang — demo 20% XP, 0% koin (dibulatkan ke bawah per baris).
4. Regenerasi nyawa — demo 1200 detik; isi ulang — demo 50 koin.
5. Nyawa habis — demo: sesi diakhiri (kecuali pada jawaban terakhir); pause/resume belum dibuat.
6. Zona waktu/hari — demo: tanggal kalender lokal perangkat, pergantian 00:00.
7. Hint/Skip — **dinonaktifkan** (tidak diimplementasikan; tombol tersembunyi).
8. Ditambahkan worker, perlu konfirmasi: hanya level LULUS yang menghitung streak; daily challenge memberi hadiah penuh berapa pun skornya; unlock tidak pernah dicabut; tipe soal tak dikenal membuat mode strict (debug) gagal boot; level setelah level terblokir tetap terkunci.
9. Bonus koin awal 50 (usulan PRD) dipakai sebagai nilai demo.

## 7. Keterbatasan & blocker
- **Android:** tidak ada Android SDK → APK/AAB tidak dibangun; flavor `history` (`com.company.jelajahnusantara`, label "Jelajah Nusantara") di `android/app/build.gradle.kts` **belum terverifikasi**. Butuh instalasi Android SDK + `ANDROID_HOME` (tidak dilakukan: dilarang instal global).
- **Web runtime:** lihat §9. `drift_worker.js` kini ada; **`sqlite3.wasm` masih hilang** (unduhan ditolak izin) → web build belum bisa membuka database dan akan menampilkan layar "Aplikasi gagal dimuat". Runtime web BELUM diverifikasi di browser.
- **QA visual:** tidak ada browser/emulator. PNG di `build/screenshots` dirender oleh engine flutter_test (bukan perangkat): emoji tampil sebagai kotak (tanpa fallback emoji di engine uji), tanpa animasi. Perbandingan manual dengan `mockup/final-design/image.png`: gaya navy/emas/hijau, stat pill, peta pulau dengan pin bernomor (emas+bintang/hijau/abu+gembok), kartu opsi A–D, panel benar hijau, kartu hasil, daftar pencapaian dengan "Klaim", pengaturan toggle — sesuai arah desain. Perbedaan: tidak ada ilustrasi raster/maskot berlisensi (diganti gradien/ikon/emoji), feedback "Jawaban Benar!" berupa panel inline bukan layar penuh, tanpa tab Toko/Bahasa/Mode Anak/Kebijakan Privasi (di luar V1), tanpa saldo koin di header kuis. **Verifikasi visual manual di perangkat tetap PENDING.**
- **Anti-tamper offline:** hanya heuristik `last_known_wall_clock` untuk regenerasi nyawa; monotonic clock reset saat reboot; daily/streak bisa dimanipulasi dengan mengubah jam (tidak foolproof).
- **Musik latar:** tidak ada aset BGM (toggle tersedia, diberi catatan).
- **Tes SQLite** memakai `libsqlite3.so.0` sistem melalui override `sqlite3/open.dart` (dependensi transitif, dengan lint ignore).
- **Codegen Drift:** `dart run build_runner build` perlu `--force-jit` di lingkungan ini.
- **Konten sejarah:** ditulis dengan bantuan AI, `sources: []`, wajib ditinjau ahli sebelum rilis.

## 9. Penyelesaian runtime web (iterasi lanjutan, 2026-10-02)

Versi terkunci (`dart pub deps`): **drift 2.31.0**, **sqlite3 2.9.4**, drift_flutter 0.2.8. Setup terdokumentasi (dibaca langsung dari `~/.pub-cache/hosted/pub.dev/drift-2.31.0/lib/wasm.dart`): `web/sqlite3.wasm` dari rilis sqlite3.dart, dan worker = program Dart yang memanggil `WasmDatabase.workerMainForOpen()` dikompilasi dengan dart2js. Tidak memakai subagent (validasi cukup dari source paket terpasang; menghindari worker redundan).

| Langkah | Hasil nyata |
|---|---|
| `web/drift_worker.dart` (`WasmDatabase.workerMainForOpen()`) + `dart compile js -O4 web/drift_worker.dart -o web/drift_worker.js` | `Compiled ... to 355,351 characters JavaScript` ✅. File samping `.deps`/`.map` dihapus (berisi path lokal). |
| `curl ... github.com/simolus3/sqlite3.dart/releases/download/sqlite3-2.9.4/sqlite3.wasm` ke `/home/dev/.hermes/cache/scratch/` | **DITOLAK izin** (`This command requires approval`). Tidak dicoba lewat executor/alat lain. |
| Alternatif `drift-2.31.0/extension/devtools/build/sqlite3.wasm` di pub-cache | **Tidak dipakai**: aset internal ekstensi DevTools, versi tidak terdokumentasi, bukan mekanisme resmi. |
| `web/web_runtime_assets.json` | Manifest versi drift/sqlite3 + sumber resmi wasm + perintah build worker. |
| Tes regresi `test/app/web_runtime_assets_test.dart` | 2 lulus (manifest = pubspec.lock; worker ada & bukan stub, tanpa `.deps`), **1 GAGAL disengaja: `web/sqlite3.wasm missing`** — penanda blocker nyata. |
| `flutter analyze` | `No issues found!` |
| `flutter test` | **`+197 ~1 -1`** — satu-satunya kegagalan adalah tes sqlite3.wasm di atas. |
| `flutter build web --release` | `✓ Built build/web`; `build/web/drift_worker.js` ada, `build/web/sqlite3.wasm` **tidak ada**. |
| Verifikasi browser | **Tidak dilakukan**: sesi agen ini tidak memiliki alat browser (ToolSearch "browser" → tidak ada; tidak ada Chrome per `flutter doctor`). Alat browser Hermes yang disebut tidak terekspos ke sesi ini. |

**Untuk menuntaskan web (butuh izin jaringan/persetujuan):**
```bash
curl -fL -o /home/dev/workspace/sodikin/game/web/sqlite3.wasm \
  https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-2.9.4/sqlite3.wasm
/home/dev/.local/share/flutter/bin/flutter test test/app/web_runtime_assets_test.dart
/home/dev/.local/share/flutter/bin/flutter build web --release
# lalu sajikan build/web via HTTP dan uji di browser: onboarding -> kuis -> result -> reload -> progres tetap
```
Catatan: OPFS/SharedWorker memerlukan konteks aman (HTTPS/localhost); drift otomatis turun ke IndexedDB bila tidak tersedia — perlu dicek di browser nyata.

**Tetap pending:** build/instal Android (Android SDK tidak ada), QA visual di perangkat/browser nyata, verifikasi runtime web end-to-end. Widget journey yang lulus **bukan** bukti aplikasi web/Android dapat dimainkan.

## 10. Perbaikan hang layar kosong di web (iterasi 2026-10-02, setelah sqlite3.wasm resmi diunduh parent)

**Gejala (laporan parent, Chrome via Hermes di http://127.0.0.1:18765):** judul "Jelajah Nusantara", `flt-scene` kosong berjam/menit; target shared worker & dedicated worker drift muncul, `drift_worker.js` diminta. (`sqlite3.wasm` tidak dilaporkan diminta.)

**Akar masalah (dari source terpasang, bukan tebakan versi):**
1. `drift-2.31.0/lib/src/web/wasm_setup.dart` — `WasmDatabaseOpener.probe()` menunggu balasan kompatibilitas worker (`workerMessages.nextNoError`) **tanpa timeout**; probe berurutan: shared worker dulu, baru dedicated.
2. `wasm_setup/shared_worker.dart` — shared worker membuat dedicated worker bersarang (`Worker(Uri.base)`) lalu menunggu balasannya **tanpa timeout**.
3. `wasm_setup/dedicated_worker.dart` — `_handleMessage(RequestCompatibilityCheck)` menjalankan cek OPFS/IndexedDB (`checkOpfsSupport`, `opfsDatabases`, `checkIndexedDbExists`; `removeEntry` di blok `finally`) **tanpa try/catch dan tanpa balasan error**. Exception async di worker tidak memicu event `error`, sehingga tidak ada balasan sama sekali.
4. `sqlite3.wasm` hanya di-fetch setelah probe selesai (saat serve). Gejala "worker dimuat, wasm tidak diminta, layar tak pernah lanjut" cocok dengan probe yang macet → `WasmDatabase.open` menggantung → `engine.hasPlayer()` di bootstrap menggantung selamanya.
5. Diperparah oleh aplikasi: layar loading lama hanya `ColoredBox`+spinner tanpa `MaterialApp`/teks/tahap, dan bootstrap tanpa timeout → tidak ada pesan apa pun.
   API worker mana yang macet di Chrome Hermes **belum dibuktikan** (perlu log konsol browser); versi worker/wasm tidak mismatch: worker dikompilasi dari drift 2.31.0 terpasang, wasm = rilis resmi sqlite3-2.9.4 = versi terkunci.

**Perbaikan (API publik drift 2.31.0; domain/ekonomi/desain/iklan tidak diubah):**
- `lib/data/db/connection/web_open_strategy.dart`: `openWithFallback` — probe worker dibatasi 8 dtk; probe gagal/timeout → fallback sqlite3.wasm di main thread dengan `IndexedDbFileSystem(dbName: name)` + `/database` (tata letak sama dengan mode IndexedDB drift, progres tidak bercabang). Jika probe sukses tapi open macet (20 dtk) → **error, bukan fallback** (permintaan serve sudah terkirim ke worker; mencegah dua penulis).
- `lib/data/db/connection/connection_web.dart` (pemilihan storage meniru `WasmDatabase.open`, log `[drift-web] storage=… missing=…`), `connection_native.dart` (drift_flutter), ekspor kondisional `connection.dart`; `AppDatabase.openNamed` memakainya. `sqlite3: 2.9.4` dijadikan dependensi langsung (versi sama, tanpa upgrade).
- `GameBootstrap`: setiap tahap bernama + timeout (konten/pengaturan 15 dtk, database 45 dtk) → `BootstrapStageTimeout`; log konsol `[bootstrap] <tahap>` / `ready` / `FAILED`.
- `main.dart`: `BootstrapLoadingView` (MaterialApp, judul, spinner, teks tahap) menggantikan layar kosong; error → `FatalBootstrapErrorView` dengan pesan tahap + "Coba lagi".
- `web/drift_worker.dart` tetap entrypoint resmi `WasmDatabase.workerMainForOpen()` (sesuai dokumentasi drift 2.31.0).

**Bukti nyata:**
| Pemeriksaan | Hasil |
|---|---|
| `flutter test test/data/db/web_open_strategy_test.dart test/app/bootstrap_timeout_test.dart` | 7/7 lulus (probe macet → fallback; probe error → fallback; probe OK → worker; open macet → error tanpa penulis kedua; fallback macet → error; DB tak pernah terbuka → `BootstrapStageTimeout("Membuka database")`; gate menampilkan tahap lalu layar error) |
| `flutter analyze` | `No issues found!` |
| `flutter test` | **`+205 ~1: All tests passed!`** |
| `flutter build web --release` | `✓ Built build/web`; `build/web/sqlite3.wasm` & `build/web/drift_worker.js` ada; `main.dart.js` memuat 6 penanda log `[drift-web]`/`[bootstrap]` |

Jujur: tes ini ditulis bersamaan dengan perbaikan (tanpa fase RED terekam; versi lama akan menggantung, bukan gagal).

**Pembedaan status:**
- ✅ Cek file/build/unit (VM): lulus.
- ⏳ **Bisa dimainkan di browser: BELUM TERVERIFIKASI.** Agen ini tidak punya alat browser; parent perlu menjalankan ulang di Chrome dan membaca konsol: harapannya `[drift-web] opened via drift worker` atau `worker probe failed … fallback` lalu `[bootstrap] ready`, lalu layar judul. Jika gagal, layar kini menampilkan tahap & penyebab (bukan kosong).
- ⏳ Android (SDK tidak ada) dan QA visual di perangkat tetap pending.
- Risiko diketahui fallback main-thread: tanpa koordinasi multi-tab (dua tab bisa saling menimpa); database yang dulu tersimpan via OPFS tidak terlihat oleh fallback IndexedDB.

## 11. Integrasi aset EduQuest Design Kit v1.0 (iterasi 2026-10-02)

Sumber: `mockup/EduQuest_Design_Kit/` (diekstrak user; **original tidak diubah**). Web worker/wasm & perbaikan startup dipertahankan (parent memverifikasi journey web nyata: XP 70 / koin 70 / progres 10%).

**Yang dibaca:** `README.md` (status: gambar **konsep**, acuan gaya — bukan aset produksi final), `tokens/design_tokens.json`, `tokens/edu_tokens.dart`, contact sheet ikon, ikon individual. **PDF panduan TIDAK terbaca:** Read PDF butuh `pdftoppm` (poppler) yang tidak terpasang; instalasi tidak diizinkan.

**Subagent:** (1) pemetaan desain read-only — membuka 28 ikon `icon_only` satu per satu + versi `with_label` yang relevan; hasil: hanya 12 layak, sisanya ditolak (potongan bawah datar pada bentuk bulat, fragmen ikon tetangga, plate label tercetak, atau di luar scope V1). (2) worker widget (kepemilikan sempit: stat_widgets, home, settings, achievements, result + 1 tes). Parent: kontrak slot ikon, theme/pubspec/manifest, salin aset, integrasi, verifikasi.

**Aset yang dibundel** (`assets/brands/history/icons/`, salinan byte-identik, SHA-256 di `MANIFEST.json`):

| Slot | Berkas | Dipakai di | Kualitas |
|---|---|---|---|
| `hud.coin` | hud_koin.png | `CoinIcon` (HUD home, hasil, pencapaian) | potongan bawah kecil |
| `hud.lives` | hud_nyawa.png | `HeartIcon` (HUD home, header kuis) | ujung hati agak tumpul |
| `hud.streak` | hud_streak.png | `FlameIcon` (HUD home) | bersih |
| `hud.trophy` | act_skor_level.png | kartu Pencapaian (48 dp), baris Skor hasil (30 dp) | potongan bawah |
| `tile.chapter` | nav_peta_chapter.png | tile Peta Chapter (home) | potongan bawah |
| `tile.profile` | nav_profil.png | tile Profil (home) | potongan bawah |
| `action.continue_adventure` | btn_lanjutkan_petualangan.png | CTA "Lanjutkan Petualangan" | potongan bawah |
| `settings.music` / `.sound` / `.vibrate` | set_musik / set_sound / set_getar | baris Musik/Efek Suara/Getar | musik: potongan bawah; lainnya bersih |
| `settings.about` / `.license` | set_tentang / set_lisensi | judul Tentang Aplikasi / Lisensi Aset | potongan bawah kecil |

Tetap Material: bottom nav, tile Tantangan Harian & Pencapaian, tombol bulat (home/lanjut/main ulang/pause), feedback benar/salah, XP, pin peta (angka/status tercetak di PNG kit). Tidak dibundel (scope): toko, mode anak, unduh konten, energi, bahasa, hint/skip, hadiah harian, ikon/kartu game lain, layar mockup penuh (tidak ada screenshot yang dirender sebagai UI palsu).

**Token:** palet `assets/brands/history/theme.json` dipetakan ke peran semantik engine (pemetaan tercatat di `_tokenMapping`; `navyLight`/`skyBottom` dipertahankan karena tidak ada di kit). `edu_tokens.dart` **tidak** diimpor mentah (kelas statis global bertabrakan dengan BrandTheme yang content-driven). **Font kit (Lilita One/Baloo 2/Nunito) tidak dibundel** — berkas font tidak ada di kit, unduhan tidak diizinkan; UI tetap memakai font bawaan.

**Mekanisme:** `BrandTheme.icons` (slot → path, dari `theme.json`), `BrandIcon(slot, fallback:)` merender PNG atau fallback Material bila slot kosong/aset rusak — tetap generik per brand pack, tidak ada logika topik.

**Bukti nyata:**
| Pemeriksaan | Hasil |
|---|---|
| `test/presentation/brand_icon_test.dart` | RED `+3 -2` (slot kosong/berkas tak ada) → GREEN `+5` (manifest provenance, larangan aset out-of-scope, render slot, fallback slot kosong, fallback path rusak) |
| `test/presentation/brand_icons_integration_test.dart` (worker) | RED `+7 -5` (`Found 0 widgets with key brand-icon-hud.coin`) → GREEN 12/12 (slot per layar, nyawa nonaktif, overflow 320×640 & 412×915 dengan brand nyata) |
| `dart format --set-exit-if-changed lib test` | 0 berubah |
| `flutter analyze` | No issues found |
| `flutter test` | **`+222 ~1: All tests passed!`** |
| `flutter build web --release` | `✓ Built build/web` |
| Render engine uji (`build/screenshots/*.png`, ditinjau parent) | ikon tampil di HUD, tile, CTA, pengaturan, pencapaian, hasil. Catatan: capture awal kosong karena decode gambar async — skrip capture kini menunggu decode. |

**Batasan / kaveat:**
- Aset = **demo visual konsep**, resolusi rendah (±100–200 px, tanpa varian 2x/3x) → bisa buram di layar ber-DPI tinggi; 9 dari 12 punya potongan bawah dari auto-crop kit.
- **Lisensi/asal gambar kit tidak dinyatakan** di README → wajib dikonfirmasi sebelum rilis toko (dicatat di MANIFEST dan di layar Pengaturan › Lisensi Aset).
- Gambar dapat muncul sesaat setelah frame pertama (tidak di-precache).
- Belum ada verifikasi visual di perangkat/browser nyata untuk iterasi ini; render engine uji ≠ kecocokan visual dengan kit. Tidak diklaim siap produksi.
- Android (SDK tidak ada) tetap pending.

## 12. Ikon aplikasi & favicon dari `mockup/icon/image.png` (iterasi 2026-10-03)

Sumber = lembar presentasi desain 1774×887 RGB (tanpa alpha), SHA-256 `53917f92…730f`, **lisensi/asal tidak diketahui**; asli tidak diubah. Detail lengkap: `assets/brands/history/app_identity/README.md` + `manifest.json`.

- **Pemrosesan:** `scripts/generate_app_identity.py` (stdlib murni — **Pillow tidak tersedia** di `/usr/bin/python3` dan tidak diinstal). Kotak crop dideteksi dari konten (flood-fill non-putih): ikon utama 31,48→792,820 (761×772, radius 170,7 px); panel favicon 1273,409→1410,547; logo wordmark 1059,641→1443,797; icon mark kompas 1489,626→1683,790. Hanya downscale (area-average); satu-satunya upscale diberi label `master_1024_UPSCALED.png`.
- **Alpha:** hanya dari mask geometris rounded-rect (bukan hapus latar); logo & icon mark tetap opaque latar putih.
- **Web:** `web/favicon.png` (32), `web/favicon.ico` (16/32/48), `web/icons/favicon-16/32/48.png`, `Icon-192/512` (sudut transparan), `Icon-maskable-192/512` (ikon di dalam lingkaran aman 80% di atas `#4EC4F4`), `apple-touch-icon.png` (180, opaque). `manifest.json` (nama, warna) dan `index.html` (link favicon/apple-touch) diperbarui.
- **Android (flavor `history` saja, `main/res` tidak diubah):** `android/app/src/history/res/mipmap-{mdpi..xxxhdpi}/ic_launcher.png` (48–192), `ic_launcher_foreground.png` (108–432, transparan, **0 piksel opaque di luar lingkaran aman 66dp/108dp** — terukur di semua densitas), `mipmap-anydpi-v26/ic_launcher.xml`, `values/ic_launcher_background.xml` (`#4EC4F4`). `play_store_512.png` (opaque) untuk unggahan manual.
- **Bukti:** `test/app/app_identity_test.dart` 5/5 (decode PNG nyata: ukuran, tipe warna, sudut transparan/opaque, zona aman maskable & adaptif, isi ICO, referensi manifest/index.html, wiring flavor, manifest provenance). Ditulis setelah ekspor (tanpa fase RED terekam; cek zona aman menangkap 14 piksel bocor pada generasi pertama yang lalu diperbaiki). `flutter analyze` bersih; `flutter test` **`+227 ~1`**; `flutter build web --release` sukses dan `build/web` memuat favicon.ico, favicon.png, icons/*.
- **Tinjauan visual:** parent membaca crop & `preview/contact_sheet.png` (dibuat dari output, bukan artwork baru).
- **Batasan:** resource Android tidak dibuild (SDK tidak ada) → adaptive icon/launcher belum diverifikasi di perangkat; favicon/PWA belum dicek di browser nyata; ikon adaptif tampak relatif kecil karena aturan zona aman; sudut Play/apple-touch diisi warna brand; master asli hanya 772 px; panel favicon 137 px.

## 8. Menjalankan
```bash
cd /home/dev/workspace/sodikin/game
/home/dev/.local/share/flutter/bin/flutter test
/home/dev/.local/share/flutter/bin/flutter build web --release      # build/web
# Android (setelah SDK tersedia): flutter run --flavor history
```
