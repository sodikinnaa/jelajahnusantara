# Panduan Rilis & CI

## Workflow
| File | Pemicu | Izin | Isi |
|---|---|---|---|
| `.github/workflows/ci.yml` | push `main`, pull request | `contents: read` | gate kualitas + build APK & web (tidak dipublikasikan) |
| `.github/workflows/release.yml` | push tag `v*`, `workflow_dispatch` (input `tag` yang **sudah ada**) | default read; job `release` `contents: write` | gate + build + upload **langsung ke GitHub Release** via `gh` (tanpa Actions artifacts) |

Action dipin ke commit SHA (`actions/checkout` v7.0.1, `actions/setup-java` v6.0.1, Temurin 17).
Flutter **3.38.7** di-clone dari `github.com/flutter/flutter` dan diverifikasi ke commit
`3b62efc2a3da49882f43c372e0bc53daef7295a6` (sama dengan `.metadata`) — `scripts/ci_install_flutter.sh`.
Android SDK memakai SDK bawaan runner `ubuntu-24.04`.

## Gate kualitas (`scripts/ci_check.sh`)
1. `flutter pub get --enforce-lockfile`
2. checksum `web/sqlite3.wasm` = aset resmi `sqlite3-2.9.4/sqlite3.wasm`
   (sha256 `922a76b182b6af69b030c8e2fdd3283ecc8e827248b20e4b1f3f3db170b52117`, dari metadata digest rilis GitHub)
3. regenerasi Drift (`dart run build_runner build --force-jit --delete-conflicting-outputs`) harus identik dengan `lib/data/db/app_database.g.dart`
4. kompilasi ulang worker (`dart compile js -O4 web/drift_worker.dart`) harus byte-identik dengan `web/drift_worker.js`
5. `dart format --set-exit-if-changed`, `flutter analyze --fatal-infos`, `flutter test`

Saat mengubah skema DB / versi drift / sqlite3: jalankan perintah 3–4 dan commit hasilnya;
perbarui `web/web_runtime_assets.json`, `SQLITE3_WASM_SHA256` di `scripts/ci_check.sh`, dan `pubspec.yaml`.

## Cara merilis
1. Naikkan `version:` di `pubspec.yaml` (`X.Y.Z+code`; nama harus sama dengan tag tanpa `v`).
2. Tambah `docs/release-notes/vX.Y.Z.md` (wajib; workflow gagal tanpa file ini).
3. Commit ke `main`, pastikan CI hijau, lalu `git tag vX.Y.Z && git push origin vX.Y.Z`.
4. Ulang build untuk tag yang sudah ada: Actions → Release → *Run workflow* → `tag`.
   Aset yang ada di-*clobber*.

Aset rilis: `jelajah-nusantara-<tag>-android.apk`, `jelajah-nusantara-<tag>-android.aab` (keduanya
ditandatangani upload key), `jelajah-nusantara-<tag>-web.zip`, `signing-verification.txt`, `SHA256SUMS.txt`.
Workflow membaca balik rilis, memastikan APK/AAB ada dan tidak kosong, dan memverifikasi checksum aset yang terunduh.

## Penandatanganan (signing)
Build release (APK + AAB) ditandatangani **upload key** dari GitHub Secrets (nama di
`github-actions-environment.txt`): `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_ALIAS`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`.

- `release.yml` gagal di awal bila salah satu secret kosong — **tidak ada fallback ke debug key**.
  Keystore didekode ke `$RUNNER_TEMP/upload.keystore` (mode 600), path-nya diberikan ke Gradle lewat
  `ANDROID_KEYSTORE_PATH`, lalu dihapus di langkah `if: always()`. Yang dicetak ke log hanya fingerprint
  SHA-256 sertifikat publik.
- `android/app/build.gradle.kts` membaca signing hanya dari environment. Tanpa `ANDROID_KEYSTORE_PATH`,
  task `assemble/bundle/package*Release` gagal sebelum dijalankan, kecuali `ALLOW_DEBUG_SIGNED_RELEASE=true`
  (dipakai **hanya** oleh build smoke `ci.yml` yang tidak dipublikasikan; CI juga menguji bahwa build release
  tanpa signing ditolak). Lokal: `flutter run --release` butuh variabel yang sama atau `ALLOW_DEBUG_SIGNED_RELEASE=true`.
- Verifikasi CI: APK via `aapt2 dump badging` + `apksigner verify --print-certs`; AAB via bundletool
  (versi dipin + sha256, `dump manifest`) + `jarsigner -verify` + `keytool -printcert -jarfile`. Sertifikat
  penanda tangan APK dan AAB harus sama dengan fingerprint upload key di keystore.
- Asumsi: aplikasi `id.siapdigital.jelajahnusantara` **belum pernah dipublikasikan** di Play; key ini adalah
  upload key baru untuk Play App Signing. Workflow tidak mempublikasikan ke Play Store.
- Backup keystore + password disimpan pemilik di luar repositori. Kehilangan upload key berarti harus
  meminta reset upload key ke Google Play. Jangan commit keystore/`key.properties` (sudah di-`.gitignore`);
  jangan unggah keystore sebagai Release asset atau Actions artifact.

Mengisi secrets dari file privat (nilai lewat stdin, tidak di command line/log):
```bash
gh secret set ANDROID_KEYSTORE_BASE64 < keystore.b64    # base64 -w0 upload.keystore
gh secret set ANDROID_KEY_ALIAS < alias.txt
gh secret set ANDROID_KEYSTORE_PASSWORD < store-password.txt
gh secret set ANDROID_KEY_PASSWORD < key-password.txt
gh secret list                                          # hanya nama + tanggal
```

## Aset yang tidak masuk repositori
Tetap ada di disk lokal, di-`.gitignore`:
- `mockup/` — design kit, mockup, `mockup/icon/image.png` (sumber `scripts/generate_app_identity.py`),
  ZIP referensi. Lisensi belum diketahui. Script identitas aplikasi hanya bisa dijalankan ulang di mesin yang punya folder ini;
  hasilnya (ikon terpasang) yang di-commit.
- `assets/brands/history/app_identity/{crops,master,preview}/` — ekspor antara (crop, master 772/1024-UPSCALED,
  contact sheet). Hash-nya tetap tercatat di `app_identity/manifest.json`; yang di-commit hanya ikon terpasang
  (`web/`, `android/app/src/history/res/`), `app_identity/{android,web}/`, manifest dan README.
- `assets/audio/source/` — paket OGG Kenney asli (CC0, URL di `assets/audio/README.md`); hanya 6 MP3 terpilih yang di-bundle.
- `build/`, `.dart_tool/`, `.scratch/`, `android/local.properties`, kredensial/keystore.
