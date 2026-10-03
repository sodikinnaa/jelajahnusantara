# Status Rilis

## v0.1.1 (demo prerelease, versionCode 2) — sedang diproses
Menggantikan v0.1.0: run Release 37094572250 gagal di verifikasi sertifikat APK (parser `apksigner`
tidak mengenali keluaran build-tools 37). Tidak ada aset v0.1.0 yang dipublikasikan; tag `v0.1.0` dipertahankan.

## v0.1.0 (demo prerelease) — gagal, tidak dipublikasikan
Verifikasi lokal sebelum commit awal (Flutter 3.38.7 / Dart 3.10.7):
- `dart format --set-exit-if-changed`: 0 berubah · `flutter analyze --fatal-infos`: bersih
- `flutter test`: 227 lulus, 1 dilewati (capture screenshot opt-in)
- regenerasi Drift (`--force-jit`) dan `web/drift_worker.js`: byte-identik
- `web/sqlite3.wasm` sha256 = digest aset resmi `sqlite3-2.9.4` (`922a76b1…0b52117`)

Bukti CI/rilis akan ditambahkan setelah workflow selesai.
