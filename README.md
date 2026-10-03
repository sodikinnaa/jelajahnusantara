# EduQuest Engine — Jelajah Nusantara (Flutter V1, tanpa iklan)

Engine game edukasi berbasis konten (*content-driven*). Produk pertama: **Jelajah Nusantara — Kuis Sejarah Indonesia**.
Spesifikasi: [`docs/README.md`](docs/README.md). Status & bukti verifikasi: [`docs/implementation-status.md`](docs/implementation-status.md).
CI & rilis: [`docs/release.md`](docs/release.md) · status rilis: [`docs/release-status.md`](docs/release-status.md).

## Menjalankan

```bash
FLUTTER=flutter                     # Flutter 3.38.7 (lihat scripts/ci_install_flutter.sh)
$FLUTTER pub get
bash scripts/ci_check.sh            # gate lengkap seperti CI (codegen, format, analyze, test)
$FLUTTER build web --release        # artefak: build/web
# Android (butuh Android SDK; di-build oleh CI):
$FLUTTER build apk --flavor history --release
```

Game dipilih lewat `--dart-define=GAME_ID=history_id` (default `history_id`). Tidak ada `if (game == ...)` di engine.

## Arsitektur singkat

```
lib/
  app/            bootstrap (GameBootstrap), DI Riverpod, go_router, root app
  core/           audio (event SFX), settings (SharedPreferences), brand theme
  domain/         Pure Dart: config/policy, model konten, quiz handler, engine & use case, ports
  data/           Drift SQLite (transaksi atomik, reward ledger), loader + validator content pack
  presentation/   layar & controller Riverpod (tanpa logika bisnis)
assets/
  content/history_id/   config, chapters, levels, lessons, questions, achievements (JSON)
  brands/history/       theme.json (palet dari mockup/final-design)
  audio/*.mp3           6 SFX terpilih (Kenney, CC0) — lihat assets/audio/README.md
test/fixtures/content/  paket uji (termasuk cooking_demo: paket topik kedua khusus uji engine generik)
```

## Keputusan V1
- **Tanpa iklan (final):** tidak ada dependensi `google_mobile_ads`, tidak ada inisialisasi SDK, tidak ada AdMob App ID, tidak ada CTA tonton iklan. `adsEnabled: true` ditolak saat bootstrap.
- Materi (lesson) selalu bisa dibaca, termasuk saat nyawa 0. Fitur nyawa bisa dimatikan via config.
- Tipe soal tak dikenal **memblokir level terdampak** (tidak dilewati diam-diam).

## ⚠️ Nilai gameplay = DEMO SEMENTARA (belum disetujui)
Nilai di `assets/content/history_id/config.json` → `policy` (`status: provisional_demo`) **belum disetujui pemilik produk**:
ambang lulus/unlock (demo: rasio 2/3 — *bukan* 70%), bintang, hadiah main ulang (demo 20% XP, 0 koin), regenerasi nyawa (demo 1200 detik),
biaya isi ulang (demo 50 koin), perilaku nyawa habis (demo: sesi diakhiri), kebijakan zona waktu (demo: tanggal kalender lokal perangkat),
hint/skip (dinonaktifkan). Semua dapat diubah lewat config tanpa mengubah kode. Aplikasi menampilkan label "nilai demo sementara".

## Konten
Materi & 30 soal ditulis dengan bantuan AI dan berstatus `needs_human_review`; **akurasi sejarah wajib ditinjau ahli**. Tidak ada sitasi sumber yang dikarang (`sources: []`).
