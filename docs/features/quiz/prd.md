# PRD: Kuis MCQ, True/False & Answer Feedback

## 1. Tujuan Fitur
Menjadi mesin evaluasi pemahaman pemain (*Quiz Engine*) yang bersifat sepenuhnya *content-agnostic*. Mendukung jenis soal Pilihan Ganda (*Multiple Choice*) 4 opsi dan Benar/Salah (*True/False*) 2 opsi, memeriksa ketepatan jawaban pengguna via *generic strategy handlers*, mengurangi saldo nyawa jika salah, memberikan umpan balik instan (*Answer Feedback BottomSheet*), serta memajukan sesi kuis ke soal berikutnya.

## 2. User Flow Konkret
1. Pengguna menekan "Mulai Kuis" dari layar Lesson.
2. Router membuka `/quiz/:levelId`. Controller menginisialisasi `QuizSession`:
   - Memuat daftar soal dari `questions.json` berdasarkan `questionIds` di `levels.json`.
   - Mengacak urutan opsi jawaban (jika diaktifkan pada config) dengan tetap mempertahankan `optionId`.
3. Layar Kuis menampilkan:
   - Header: Tombol keluar (X), progress bar soal (misal: "Soal 2 dari 3"), dan sisa Nyawa (❤️ 5).
   - Kartu Pertanyaan: Teks soal sejarah (dan gambar pendukung jika ada).
   - Pilihan Jawaban: 4 kartu opsi (MCQ) atau 2 kartu opsi (True/False).
4. Pengguna memilih satu opsi jawaban lalu menekan **"Periksa Jawaban"**:
   - UI mengunci interaksi tombol untuk mencegah *double tap*.
   - Handler memvalidasi pilihan terhadap `correctOptionId`.
5. **Jawaban Benar:**
   - Memutar SFX `correct.mp3`.
   - Menampilkan *Feedback BottomSheet* warna hijau: "✓ BENAR!", bonus +10 XP, dan penjelasan sejarah singkat.
6. **Jawaban Salah:**
   - Memutar SFX `wrong.mp3`.
   - Menampilkan *Feedback BottomSheet* warna merah: "✕ BELUM TEPAT", pengurangan nyawa (-1 ❤️), menampilkan jawaban yang benar, dan penjelasan sejarah.
   - Mengurangi nyawa di SQLite: `lives = max(0, lives - 1)`.
7. Pengguna menekan tombol **"Lanjut"** pada BottomSheet:
   - Jika masih ada soal berikutnya: Lanjut ke pertanyaan berikutnya.
   - Jika nyawa habis (0): Sesi kuis dihentikan, muncul dialog Game Over / Out of Lives.
   - Jika soal terakhir selesai: Navigasi berpindah ke layar `/result`.

## 3. Aturan & Invariants
- **Invariant 1:** Identitas soal dan opsi jawaban WAJIB menggunakan String alfanumerik stabil (`id` dan `optionId`), DILARANG mengandalkan indeks array numerik (`0, 1, 2, 3`).
- **Invariant 2:** Setiap jawaban salah mengurangi tepat 1 nyawa jika `livesEnabled == true`. Jawaban benar tidak mengurangi nyawa.
- **Invariant 3:** Pengguna tidak dapat mengubah pilihan jawaban setelah tombol "Periksa Jawaban" ditekan.
- **Invariant 4:** Modul Quiz Engine tidak boleh memiliki logika khusus sejarah. Seluruh evaluasi bersifat generik berbasis model data.

## 4. Data Contract (Fields & Relasi Nyata)

### Content Pack: `questions.json` (Schema Usulan, Belum Diimplementasikan)
```json
[
  {
    "id": "q_hist_001",
    "type": "multiple_choice",
    "question": "Siapakah raja terbesar Kerajaan Kutai yang tercatat menyedekahkan 20.000 ekor sapi?",
    "options": [
      {"id": "opt_01", "text": "Kudungga"},
      {"id": "opt_02", "text": "Aswawarman"},
      {"id": "opt_03", "text": "Mulawarman"},
      {"id": "opt_04", "text": "Purnawarman"}
    ],
    "correctOptionId": "opt_03",
    "explanation": "Raja Mulawarman adalah cucu dari Kudungga yang membawa Kerajaan Kutai menuju puncak kejayaan."
  },
  {
    "id": "q_hist_002",
    "type": "true_false",
    "question": "Prasasti Yupa ditulis menggunakan huruf Pallawa dan bahasa Sanskerta.",
    "options": [
      {"id": "opt_tf_true", "text": "Benar"},
      {"id": "opt_tf_false", "text": "Salah"}
    ],
    "correctOptionId": "opt_tf_true",
    "explanation": "Tujuh prasasti Yupa yang ditemukan di Muara Kaman seluruhnya terpahat dalam aksara Pallawa."
  }
]
```

## 5. Edge Cases
- **Aplikasi dimatikan paksa (*app kill*) saat feedback sheet terbuka:** Saat dibuka kembali, kuis dianggap batal dan nyawa yang telah berkurang tetap tersimpan di SQLite.
- **Tipe soal tidak dikenali (*unknown question type*):** Validasi menandai level tidak kompatibel dan menampilkan pesan pembaruan diperlukan; jangan melewati soal karena dapat mengubah skor, kelulusan, dan reward. Progres lama tetap dipertahankan.
- **Opsi jawaban memiliki teks sangat panjang:** Komponen kartu opsi menyesuaikan tinggi secara dinamis (*auto-wrap text*).

## 6. Dependency
- `QuizHandlerFactory`, `MCQQuizHandler`, `TrueFalseQuizHandler`.
- `LivesNotifier` (manajemen pemotongan nyawa).
- `AudioPlayerInterface` (memutar SFX audio benar/salah).
- `go_router` (navigasi ke `/result`).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Menjawab Kuis Pilihan Ganda dengan Benar
- **Given** soal `q_hist_001` aktif dengan opsi `opt_03` sebagai jawaban benar.
- **When** pemain memilih `opt_03` dan menekan "Periksa Jawaban".
- **Then** audio `correct.mp3` berbunyi, BottomSheet hijau muncul menampilkan "✓ BENAR!", saldo nyawa tidak berkurang, dan skor sesi bertambah 1.

### Skenario 2: Menjawab Salah dan Pemotongan Nyawa
- **Given** pemain memiliki 5 nyawa dan sedang mengerjakan soal `q_hist_001`.
- **When** pemain memilih `opt_01` (Kudungga) dan menekan "Periksa Jawaban".
- **Then** audio `wrong.mp3` berbunyi, BottomSheet merah muncul menampilkan "✕ BELUM TEPAT", jawaban benar `opt_03` disorot, dan saldo nyawa di SQLite berkurang menjadi 4.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Soal Multiple Choice dan True/False, total ±30 soal untuk 10 level.
- **Proposed Staging:**
  - *Fase 1 (MVP):* Handler MCQ dan True/False dengan umpan balik visual dan audio lokal.
  - *Future:* Dukungan tipe soal lanjutan: *Image Choice*, *Fill-in-the-Blank*, dan *Matching/Ordering*.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Lives habis dan pemulihan sesi:** Penghentian sesi pada flow di atas merupakan usulan, bukan keputusan yang telah disetujui. Tentukan apakah sesi dijeda atau dibatalkan, termasuk ketika aplikasi ditutup. Jika lives dinonaktifkan, aturan game over karena lives tidak berlaku.
- **Mekanika Hint & Skip:** Apakah pemain dapat membelanjakan koin untuk bantuan di kuis? (*Usulan:* Fitur Hint seharga 20 Koin untuk mengeliminasi 2 opsi salah, dan fitur Skip seharga 50 Koin tanpa penalti nyawa).
