# App identity — Jelajah Nusantara (`history` brand)

Ikon aplikasi, favicon, dan crop logo yang **dipotong & diperkecil** dari lembar presentasi desain yang diberikan user. Tidak ada artwork baru yang digambar atau di-generate.

- **Sumber:** `mockup/icon/image.png` (1774×887, PNG RGB **tanpa alpha**), SHA-256 `53917f926f733984a8ed14e21422f54b7563e65676ae9cf453d2b975b774730f`. Berkas asli tidak diubah. (`/mockup/` tidak masuk repositori — lihat `.gitignore`.)
- **Lisensi / asal gambar: TIDAK DIKETAHUI.** Wajib dikonfirmasi pemilik produk sebelum rilis toko.
- **Generator:** `python3 scripts/generate_app_identity.py generate --install` (stdlib murni; Pillow tidak tersedia & tidak diinstal). Detail lengkap per berkas (ukuran, alpha, SHA-256): `manifest.json`.

## Kotak crop (dideteksi dari konten: flood-fill piksel non-putih dari titik seed)

| Panel | Kotak x0,y0 → x1,y1 | Ukuran | Catatan |
|---|---|---|---|
| Ikon utama (karakter + wordmark) | 31,48 → 792,820 | 761×772 | radius sudut terukur 170,7 px |
| Panel favicon (kepala karakter) | 1273,409 → 1410,547 | 137×138 | radius ±27 px; desain khusus ukuran kecil |
| Logo wordmark (tanpa karakter) | 1059,641 → 1443,797 | 384×156 | latar putih, opaque |
| Icon mark (kompas) | 1489,626 → 1683,790 | 194×164 | latar putih, opaque |

Label "1024×512 / 512×512" pada lembar adalah ukuran yang dimaksud desain, **bukan** resolusi nyata panel.
Panel "Adaptive Background" berbentuk lingkaran sehingga tidak dipakai; background adaptif = warna brand `#4EC4F4` (token "sky" kit).

## Transparansi
Sumber tidak punya alpha. Transparansi di output **hanya** berasal dari mask geometris (rounded-rect, anti-alias 4×4, inset 2 px untuk membuang tepi putih) — tidak ada penghapusan latar berbasis warna. Logo & icon mark tetap **opaque berlatar putih** (huruf "NUSANTARA" putih → auto-transparansi akan merusak teks).

## Output

| Berkas | Ukuran | Alpha | Dipakai di |
|---|---|---|---|
| `web/favicon-16/32/48.png` | 16/32/48 | RGBA | `web/icons/favicon-16.png`, `web/favicon.png` (32), `web/icons/favicon-48.png` |
| `web/favicon.ico` | 16+32+48 (PNG-in-ICO) | RGBA | `web/favicon.ico` |
| `web/Icon-192.png`, `Icon-512.png` | 192, 512 | RGBA (sudut transparan) | `web/icons/` (purpose any) |
| `web/Icon-maskable-192/512.png` | 192, 512 | penuh opaque | `web/icons/` (purpose maskable; ikon di dalam lingkaran 80%) |
| `web/apple-touch-icon.png` | 180 | RGB opaque | `web/icons/apple-touch-icon.png` |
| `android/mipmap-{m,h,xh,xxh,xxxh}dpi/ic_launcher.png` | 48/72/96/144/192 | RGBA | `android/app/src/history/res/` (legacy) |
| `android/mipmap-*/ic_launcher_foreground.png` | 108/162/216/324/432 | RGBA, latar transparan | `android/app/src/history/res/` (adaptive, API 26+) |
| `android/play_store_512.png` | 512 | RGB opaque | unggahan Play Console (manual) |
| `master/master_native_772.png` | 772 | RGBA | master resolusi asli |
| `master/master_1024_UPSCALED.png` | 1024 | RGBA | **UPSCALE bilinear** — tidak ada detail baru, hanya kenyamanan |
| `crops/*` | asli + versi kecil | lihat manifest | logo/mark untuk dokumen & splash di masa depan |
| `preview/contact_sheet.png` | 1100×520 | — | tinjauan: ikon adaptif di bawah mask lingkaran/rounded/kotak + ukuran legacy/favicon |

Android adaptive: `mipmap-anydpi-v26/ic_launcher.xml` + `values/ic_launcher_background.xml` di flavor `history` saja (`main/res` tidak diubah).

## Pemeriksaan & batasan
- Foreground adaptif: ikon diperkecil agar seluruhnya masuk lingkaran aman 66dp/108dp → **0 piksel opaque di luar lingkaran 66dp** di semua densitas (terukur, lihat `manifest.json`). Konsekuensi: ikon tampak relatif kecil di launcher; area sisa berwarna `#4EC4F4`.
- Play Store 512 & apple-touch 180 butuh persegi opaque: sudut bulat sumber diisi `#4EC4F4` (sudut bawah hijau → sedikit beda warna; sebagian besar tertutup pembulatan Play/iOS).
- Panel favicon hanya 137 px → favicon 16–48 hasil downscale saja; master utama hanya 772 px → semua ukuran ≤ 512 hasil downscale.
- Belum diverifikasi di perangkat Android nyata (Android SDK tidak tersedia) maupun pemeriksaan visual browser untuk iterasi ini.
