# PRD: Materi Pembelajaran (Lesson)

## 1. Tujuan Fitur
Menyediakan materi ringkas edukatif (*bite-sized microlearning*) yang dibaca pemain sebelum menghadapi sesi kuis evaluasi. Memuat judul topik, narasi sejarah yang padat dan mudah dipahami, ilustrasi visual (tokoh, artefak, atau candi), fakta menarik (*fun fact*), serta poin penting (*highlights*).

> [!IMPORTANT]
> **PRINSIP FUNDAMENTAL EDUKASI:**
> Materi pembelajaran (*Lesson*) HARUS SELALU DAPAT DIAKSES GRATIS tanpa pengurangan nyawa (Lives), tanpa kewajiban menonton iklan (Ads), dan tanpa koneksi internet (100% Offline). Akses belajar tidak boleh dihambat oleh energi permainan.

## 2. User Flow Konkret
1. Pengguna memilih level aktif dari Home atau Peta Level.
2. Router membuka rute `/lesson/:lessonId`.
3. Layar Lesson memuat data materi dari `lessons.json` berdasarkan `lessonId`.
4. Komponen UI menyajikan:
   - Header: Tombol kembali, judul materi, dan indikator chapter.
   - Kartu Ilustrasi: Gambar artefak/tokoh sejarah (format WebP lokal).
   - Konten Teks: Penjelasan ringkas (maksimal 2–3 paragraf singkat, ramah usia 12+).
   - Kotak Fakta Unik (*Fun Fact Box*): Trivia menarik dengan ikon lampu/bintang.
   - Poin Penting (*Pill Highlights*): Kata kunci penting (misal tahun, nama prasasti).
5. Di bagian bawah layar, terdapat tombol CTA **"Mulai Kuis"**.
6. Pengguna menekan "Mulai Kuis":
   - Sistem memeriksa saldo Nyawa (`currentLives > 0` jika fitur nyawa aktif).
   - Jika nyawa tersedia: Navigasi berpindah ke `/quiz/:levelId`.
   - Jika nyawa 0: Menampilkan dialog isi ulang nyawa (Koin), namun pengguna tetap bebas membaca materi pelajaran selama yang diinginkan.

## 3. Aturan & Invariants
- **Invariant 1:** Membaca materi Lesson DILARANG KERAS mengurangi saldo Nyawa pemain dalam kondisi apa pun.
- **Invariant 2:** Lesson dapat dibaca ulang (*revisited*) tanpa batas kapan saja, baik sebelum kuis dikerjakan maupun setelah level tamat.
- **Invariant 3:** Jika berkas gambar WebP tidak ditemukan di storage, sistem wajib menampilkan *fallback illustration* bawaan tanpa melemparkan *unhandled exception*.

## 4. Data Contract (Fields & Relasi Nyata)

### Content Pack: `lessons.json`
```json
[
  {
    "id": "lesson_hist_001",
    "title": "Prasasti Yupa & Kerajaan Kutai",
    "content": "Kerajaan Kutai Martapura di Kalimantan Timur merupakan kerajaan Hindu tertua di Nusantara yang berdiri sekitar abad ke-4 Masehi. Keberadaan kerajaan ini dibuktikan melalui penemuan tujuh buah tiang batu tertulis yang disebut Yupa.",
    "image": "assets/content/history_id/images/lessons/yupa_kutai.webp",
    "funFact": "Prasasti Yupa ditulis menggunakan huruf Pallawa dan bahasa Sanskerta, mencatat kedermawanan Raja Mulawarman yang menyedekahkan 20.000 ekor sapi kepada para kaum Brahmana.",
    "highlights": [
      "Abad ke-4 Masehi",
      "Kalimantan Timur",
      "Raja Mulawarman",
      "Huruf Pallawa & Sanskerta"
    ]
  }
]
```

## 5. Edge Cases
- **Teks konten sangat panjang pada layar HP kecil:** Bungkus seluruh konten dalam `SingleChildScrollView` dengan layout responsif agar tombol CTA tidak tertutup keyboard atau terpotong.
- **Pengguna menekan tombol 'Back' sistem saat membaca materi:** Kembali ke Peta Level tanpa merusak state progres.

## 6. Dependency
- `IContentRepository` (membaca berkas `lessons.json` dari asset bundle).
- `go_router` (navigasi ke sesi kuis `/quiz/:levelId`).
- `LivesNotifier` (validasi ketersediaan nyawa sebelum melangkah ke kuis).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Membuka Materi Pembelajaran Secara Lengkap
- **Given** berkas `lessons.json` memuat data `lesson_hist_001`.
- **When** pemain membuka level 1.
- **Then** layar Lesson menampilkan judul "Prasasti Yupa & Kerajaan Kutai", gambar terkait, teks narasi, fun fact, dan tombol "Mulai Kuis" aktif.

### Skenario 2: Akses Pelajaran Bebas Nyawa Saat Nyawa Kosong
- **Given** saldo nyawa pemain bernilai 0 (`current_lives == 0`).
- **When** pemain membuka layar Lesson level 1.
- **Then** seluruh materi pelajaran dapat dibaca secara penuh tanpa hambatan, namun penekanan tombol "Mulai Kuis" menampilkan modal pengingat pengisian nyawa.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** 10 Lesson teks dan gambar untuk 10 Level Chapter 1.
- **Proposed Staging:**
  - *Fase 1 (MVP):* Teks, gambar WebP lokal, fun fact, dan poin penting.
  - *Future:* Audio Narration (Voice Over pencerita sejarah) dan glosarium interaktif saat kata kunci di-tap.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Review Konten AI & Lisensi Hak Cipta:** Semua narasi sejarah dan aset visual wajib diverifikasi sumber aslinya oleh tim editorial untuk memastikan akurasi sejarah dan kepatuhan hak cipta bebas royalti.
