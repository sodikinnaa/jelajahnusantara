# Verifikasi browser lokal V1 oleh parent

Scope: Chrome aktual lewat browser tool Hermes, origin http://127.0.0.1:18765, build/web. Tidak ada deployment publik. Server lokal hanya loopback.

## Bukti runtime

- sqlite3.wasm resmi versi 2.9.4 diunduh setelah izin eksplisit user.
- Flutter build web release berhasil; terdapat warning font CupertinoIcons yang belum menjadi error build.
- Perbaikan startup worker oleh Claude diverifikasi dengan app mencapai title screen dan menjalankan journey di browser, bukan hanya widget test.
- Semantics Flutter diaktifkan untuk membaca DOM dan melakukan interaksi berdasarkan posisi elemen.
- Mulai -> onboarding -> nama QA Lokal -> Home berhasil.
- Home awal: 0 XP, 50 Koin, 5/5 lives, 0% progres.
- Lesson Kerajaan Kutai terbuka, termasuk pemberitahuan konten belum ditinjau ahli.
- Quiz 3 soal: MCQ Yupa, true/false Pallawa/Sanskerta, MCQ Mulawarman. Semua dijawab benar; feedback benar teramati.
- Result: skor 3/3, +70 XP, +20 Koin, achievement Langkah Pertama siap diklaim.
- Reload lalu tombol Mulai: profil QA Lokal tetap ada, 70/100 XP, saldo 70 Koin, streak 1, progres 10%, level berikutnya Kerajaan Tarumanegara. Reward tidak bertambah pada reload.

## Batas verifikasi

- Journey nyata satu level, bukan semua level/fitur.
- Tidak ada QA perbandingan visual pixel terhadap final-design; DOM/semantics tidak membuktikan kualitas ilustrasi atau kesamaan desain.
- Worker capability-probe issue spesifik pada Chrome belum diketahui secara pasti; keberhasilan journey membuktikan jalur runtime terbaru dapat berjalan pada sesi ini, bukan semua browser.
- Fallback database tanpa koordinasi multi-tab dan potensi beda backend OPFS/IndexedDB tetap perlu ditangani sebelum rilis.
- Android SDK belum tersedia; APK/AAB dan pengujian Android belum terverifikasi.
- Nilai gameplay masih demo/provisional; konten sejarah memerlukan review manusia.

## Pemeriksaan otomatis parent

- Sebelum startup repair: flutter analyze bersih, 198 test lulus dan 1 skip setelah download wasm.
- Sesudah startup repair parent menjalankan ulang: flutter analyze bersih, flutter test 205 lulus dan 1 skip. Log aktual: /home/dev/.hermes/cache/scratch/eduquest-startup-final-tests.log.
