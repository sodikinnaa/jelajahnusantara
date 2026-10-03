# Audio EduQuest

## Sumber dan lisensi

Author: Kenney. Kedua paket berlisensi CC0 dan mengizinkan penggunaan pribadi, pendidikan, dan komersial. Atribusi tidak wajib. File License.txt asli dipertahankan pada masing-masing folder source.

- Interface Sounds: https://kenney.nl/assets/interface-sounds
- ZIP: https://kenney.nl/media/pages/assets/interface-sounds/fa43c1dd4d-1677589452/kenney_interface-sounds.zip
- Music Jingles: https://kenney.nl/assets/music-jingles
- ZIP: https://kenney.nl/media/pages/assets/music-jingles/f37e530b9e-1677590399/kenney_music-jingles.zip

## Kandidat pemetaan event

Pemetaan awal berdasarkan kategori/nama file, belum dikurasi dengan mendengarkan. Bukan keputusan final sound design. MP3 merupakan konversi aktual dari OGG menggunakan FFmpeg libmp3lame, kualitas VBR 4; bukan sekadar mengganti ekstensi.

| Event / file siap integrasi | File asli relatif terhadap source/ |
|---|---|
| click.mp3 | interface-sounds/Audio/click_001.ogg |
| correct.mp3 | interface-sounds/Audio/confirmation_001.ogg |
| wrong.mp3 | interface-sounds/Audio/error_001.ogg |
| level_complete.mp3 | music-jingles/Audio/Pizzicato jingles/jingles_PIZZI00.ogg |
| achievement.mp3 | music-jingles/Audio/Pizzicato jingles/jingles_PIZZI01.ogg |
| player_level_up.mp3 | music-jingles/Audio/Pizzicato jingles/jingles_PIZZI02.ogg |

## Isi dan verifikasi

- source/interface-sounds/Audio/: 100 OGG asli.
- source/music-jingles/Audio/: 85 OGG asli; Preview.ogg terpisah berisi preview paket.
- 6 MP3 kandidat event di folder ini.
- Integritas kedua ZIP lolos pemeriksaan CRC sebelum ekstraksi.
- FFmpeg berhasil mendecode seluruh 192 file audio (186 OGG termasuk preview dan 6 MP3), tanpa error.
- Tidak ada musik latar panjang yang dipilih/download; Music Jingles berisi cuplikan pendek, bukan background loop.
- Integrasi Flutter belum dilakukan: belum ada pubspec.yaml aplikasi dalam proyek ini. Saat implementasi, bundle hanya file event terpilih, jangan seluruh source/ untuk menghindari aset tidak terpakai.
