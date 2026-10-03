# PRODUCT REQUIREMENTS DOCUMENT
## EduQuest Engine — Jelajah Nusantara

**Platform:** Android  
**Framework:** Flutter  
**Produk pertama:** Jelajah Nusantara — Kuis Sejarah Indonesia  
**Arsitektur:** Reusable / Content-Driven Educational Game Engine  
**Target distribusi:** Google Play Store  
**Mode:** Offline-first

---

# 1. Product Vision

Membangun sebuah **reusable educational game engine menggunakan Flutter** yang memungkinkan satu source code digunakan untuk menghasilkan banyak game pembelajaran.

Produk pertama yang dibuat menggunakan engine ini adalah:

> **Jelajah Nusantara — Kuis Sejarah Indonesia**

Namun source code tidak boleh dibuat khusus untuk sejarah.

Target akhirnya:

```text
                    EDUQUEST ENGINE
                         Flutter
                           │
          ┌────────────────┼────────────────┐
          ↓                ↓                ↓
 Jelajah Nusantara    Coding Quest     Cooking Quest
          ↓                ↓                ↓
     Play Store        Play Store        Play Store
```

Untuk membuat aplikasi baru, developer cukup mengganti:

- App Name
- Package Name
- Application ID
- Icon
- Splash Screen
- Branding
- Theme
- Content Pack
- AdMob Configuration
- Store Listing

Core gameplay tidak ditulis ulang.

---

# 2. Tujuan Produk

EduQuest Engine harus memungkinkan pembuatan berbagai game seperti:

- Kuis Sejarah Indonesia
- Kuis Geografi Indonesia
- Kuis Pengetahuan Umum
- Belajar Komputer
- Belajar Coding di HP
- Belajar HTML
- Belajar Flutter
- Belajar Excel
- Belajar Akuntansi
- English Quest
- Cooking Quest
- Interview Quest

Semua menggunakan satu engine.

---

# 3. Target User Produk Pertama

Target utama:

- Pelajar SMP/SMA
- Mahasiswa
- Pengguna yang menyukai trivia
- Pengguna yang ingin belajar sejarah dengan cara ringan

Target usia:

**12+**

Gameplay dibuat sederhana agar dapat dimainkan pengguna umum.

---

# 4. Core Gameplay

Alur utama:

```text
SPLASH
   ↓
ONBOARDING
   ↓
HOME
   ↓
PILIH CHAPTER
   ↓
PILIH LEVEL
   ↓
LESSON
   ↓
QUIZ
   ↓
RESULT
   ↓
XP + COIN
   ↓
UNLOCK LEVEL
   ↓
NEXT LEVEL
```

Target durasi satu level:

**2–5 menit.**

---

# 5. Home Screen

Home menampilkan:

- Avatar
- Nama pemain
- Player Level
- XP
- Coin
- Lives
- Daily Streak
- Progress
- Continue Learning
- Daily Challenge
- Achievement

Contoh:

```text
JELAJAH NUSANTARA

Level 8
XP 1.250 / 1.500

❤️ 5     🪙 840     🔥 7

[ LANJUTKAN PERJALANAN ]

Progress
████████░░ 78%

Daily Challenge
[ MAIN ]
```

---

# 6. Chapter System

Produk pertama menggunakan chapter:

### Chapter 1
Kerajaan Nusantara

### Chapter 2
Kedatangan Bangsa Eropa

### Chapter 3
Perlawanan terhadap Kolonialisme

### Chapter 4
Kebangkitan Nasional

### Chapter 5
Pendudukan Jepang

### Chapter 6
Proklamasi Kemerdekaan

### Chapter 7
Mempertahankan Kemerdekaan

### Chapter 8
Indonesia Modern

Target full release:

**±100 level**

Namun MVP development cukup:

**1 chapter + 10 level.**

---

# 7. Level System

Setiap level memiliki struktur:

```text
Level Intro
    ↓
Materi Singkat
    ↓
Quiz
    ↓
Quiz
    ↓
Quiz
    ↓
Result
```

Level memiliki:

```text
ID
Title
Description
Chapter
Lesson
Questions
XP Reward
Coin Reward
Unlock Requirement
```

---

# 8. Lesson System

Materi tidak boleh hardcoded di Flutter Widget.

Materi berasal dari Content Pack.

Lesson dapat memiliki:

- Title
- Text
- Image
- Fun Fact
- Highlight
- Explanation

Contoh:

```json
{
  "id": "lesson_001",
  "title": "Proklamasi Kemerdekaan",
  "content": "Indonesia memproklamasikan kemerdekaan pada 17 Agustus 1945.",
  "image": "assets/content/history/images/proklamasi.webp"
}
```

---

# 9. Quiz Engine

Quiz Engine merupakan bagian dari **Core Engine**.

Engine tidak boleh mengetahui apakah pertanyaan tersebut tentang sejarah, coding, memasak, atau topik lainnya.

Jenis quiz yang disiapkan:

### MVP

- Multiple Choice
- True / False

### Versi berikutnya

- Image Choice
- Matching
- Ordering
- Fill Blank
- Multiple Select

Contoh Multiple Choice:

```json
{
  "id": "question_001",
  "type": "multiple_choice",
  "question": "Siapa yang membacakan teks Proklamasi?",
  "options": [
    "Soekarno",
    "Mohammad Hatta",
    "Sutan Sjahrir",
    "Ahmad Soebardjo"
  ],
  "correctAnswer": 0,
  "explanation": "Soekarno membacakan teks Proklamasi pada 17 Agustus 1945."
}
```

---

# 10. Answer Feedback

Ketika jawaban benar:

```text
✓ BENAR!

+10 XP

Soekarno membacakan teks
Proklamasi pada 17 Agustus 1945.

[ LANJUT ]
```

Ketika salah:

```text
✕ BELUM TEPAT

Jawaban:
Soekarno

Penjelasan:
...

❤️ -1

[ LANJUT ]
```

---

# 11. XP System

XP merupakan bagian dari Core Engine.

Default:

```text
Correct Answer = +10 XP
Complete Level = +20 XP
Perfect Level = +20 Bonus XP
Daily Challenge = +100 XP
```

Konfigurasi reward harus dapat diubah melalui config.

---

# 12. Player Level

Contoh:

```text
Level 1 → 0 XP
Level 2 → 100 XP
Level 3 → 250 XP
Level 4 → 450 XP
...
```

Level calculation dibuat oleh:

```text
ProgressionService
```

bukan oleh UI.

---

# 13. Coin System

Coin diperoleh melalui:

- Complete Level
- Perfect Level
- Daily Reward
- Daily Challenge
- Achievement
- Rewarded Ads

Coin dapat digunakan untuk:

- Hint
- Tambah lives
- Skip
- Avatar
- Cosmetic

Nama currency harus configurable.

Misalnya:

```json
{
  "currencyName": "Koin",
  "currencyIcon": "coin"
}
```

Game lain dapat menggunakan:

```text
Diamond
Point
Star
Token
```

tanpa mengubah engine.

---

# 14. Lives System

Default:

```text
MAX_LIVES = 5
```

Jawaban salah:

```text
-1 Life
```

Lives dapat diperoleh melalui:

- Regeneration
- Coin
- Daily Reward
- Rewarded Ads

Fitur lives harus dapat dinonaktifkan melalui config.

Contoh:

```json
{
  "livesEnabled": true,
  "maxLives": 5
}
```

---

# 15. Streak System

Pemain mendapatkan streak jika menyelesaikan minimal satu level setiap hari.

```text
🔥 1
🔥 2
🔥 3
...
```

Reward:

```text
3 Days
7 Days
14 Days
30 Days
```

---

# 16. Achievement System

Achievement bersifat data-driven.

Contoh:

```json
{
  "id": "complete_10",
  "title": "Pejuang Pemula",
  "description": "Selesaikan 10 level.",
  "type": "level_completed",
  "target": 10,
  "rewardCoins": 100
}
```

Dengan demikian achievement game lain juga cukup mengganti JSON.

---

# 17. Daily Challenge

Setiap hari engine mengambil pertanyaan random dari question bank.

Contoh:

```text
DAILY CHALLENGE

10 Pertanyaan

Reward:
+100 XP
+50 Coins

[ MULAI ]
```

---

# 18. Progress System

Progress yang disimpan:

```text
Current Chapter
Current Level
Completed Levels
Score
XP
Player Level
Coins
Lives
Streak
Achievements
Daily Challenge
Settings
```

Progress harus tetap tersedia setelah aplikasi ditutup.

---

# 19. Offline First

Core gameplay harus dapat berjalan tanpa internet.

Yang tersedia offline:

- Lesson
- Quiz
- XP
- Coin
- Lives
- Progress
- Achievement
- Streak
- Daily Challenge

Internet hanya diperlukan untuk fitur seperti:

- Ads
- Analytics
- Future content update
- Future leaderboard

---

# 20. Reusable System — CRITICAL REQUIREMENT

Aplikasi wajib dibangun sebagai:

# REUSABLE EDUCATIONAL GAME ENGINE

Bukan:

```text
History Game Source Code
```

melainkan:

```text
EduQuest Engine
+
Content Pack
+
Brand Pack
+
Build Configuration
```

---

# 21. Arsitektur Reusable

```text
                FLUTTER APP
                     │
             EDUQUEST ENGINE
                     │
      ┌──────────────┼──────────────┐
      │              │              │
 Gameplay Engine  Progress      Monetization
      │              │              │
      └──────────────┼──────────────┘
                     │
               Game Config
                     │
          ┌──────────┴──────────┐
          │                     │
     Content Pack          Branding Pack
```

---

# 22. Core Engine

Core Engine menangani:

```text
Quiz Engine
Lesson Engine
Chapter Engine
Level Engine
XP Engine
Coin Engine
Lives Engine
Streak Engine
Achievement Engine
Progress Engine
Daily Challenge
Navigation
Storage
Ads
Audio
Settings
```

Tidak boleh terdapat logic seperti:

```dart
if (game == "history") {
   ...
}
```

Core harus generic.

---

# 23. Content Pack

Struktur:

```text
assets/
└── content/
    ├── history_id/
    │   ├── config.json
    │   ├── chapters.json
    │   ├── levels.json
    │   ├── lessons.json
    │   ├── questions.json
    │   ├── achievements.json
    │   │
    │   └── images/
    │
    ├── coding_mobile/
    │
    └── cooking/
```

---

# 24. Branding Pack

```text
assets/
└── brands/
    ├── history/
    │   ├── logo.webp
    │   ├── splash.webp
    │   ├── mascot.webp
    │   ├── theme.json
    │   └── images/
    │
    ├── coding/
    │
    └── cooking/
```

---

# 25. Game Configuration

Setiap produk memiliki konfigurasi.

Contoh:

```json
{
  "gameId": "history_id",
  "appName": "Jelajah Nusantara",
  "contentPack": "history_id",
  "brandPack": "history",
  "currencyName": "Koin",
  "xpEnabled": true,
  "livesEnabled": true,
  "streakEnabled": true,
  "achievementEnabled": true,
  "dailyChallengeEnabled": true,
  "adsEnabled": true
}
```

---

# 26. Flutter Environment Configuration

Gunakan build configuration untuk menentukan produk.

Contoh:

```text
GAME_ID=history_id
APP_NAME=Jelajah Nusantara
PACKAGE_NAME=com.company.jelajahnusantara
CONTENT_PACK=history_id
BRAND_PACK=history
```

Produk lain:

```text
GAME_ID=coding_mobile
APP_NAME=Coding Quest
PACKAGE_NAME=com.company.codingquest
CONTENT_PACK=coding_mobile
BRAND_PACK=coding
```

---

# 27. Flutter Flavor

Gunakan **Flutter Flavors** untuk mempermudah build banyak aplikasi.

Contoh flavor:

```text
history
coding
cooking
geography
```

Build:

```text
flutter build appbundle --flavor history
```

atau:

```text
flutter build appbundle --flavor coding
```

Targetnya:

```text
ONE CODEBASE
     ↓
FLAVOR
     ↓
CONTENT
     ↓
BRANDING
     ↓
AAB
```

---

# 28. Technology Stack

## Frontend / Game

**Flutter + Dart**

Flutter menangani:

- UI
- Animation
- Gameplay
- Navigation
- State
- Local data
- Android build

Tidak membutuhkan Unity untuk gameplay sederhana ini.

---

# 29. State Management

Rekomendasi:

**Riverpod**

Digunakan untuk:

```text
Player State
Game State
Progress
XP
Coins
Lives
Settings
Quiz Session
```

UI tidak boleh mengatur business logic langsung.

---

# 30. Navigation

Gunakan:

**go_router**

Route:

```text
/
/onboarding
/home
/chapters
/chapter/:id
/level/:id
/lesson/:id
/quiz/:id
/result
/profile
/achievements
/daily
/settings
```

---

# 31. Local Database

Gunakan:

**SQLite**

Flutter package dapat menggunakan:

**Drift**

Database menyimpan:

```text
player_progress
level_progress
achievement_progress
daily_progress
streak
settings
```

---

# 32. Lightweight Storage

Untuk konfigurasi sederhana gunakan:

**SharedPreferences**

Contoh:

```text
onboardingCompleted
soundEnabled
musicEnabled
vibrationEnabled
selectedAvatar
```

Data progress utama tetap menggunakan database.

---

# 33. Content Format

Gunakan:

**JSON**

Keuntungan:

- Mudah dibuat.
- Mudah di-generate.
- Bisa dibuat menggunakan AI.
- Mudah diganti.
- Tidak bergantung pada Flutter code.
- Bisa dikembangkan menjadi CMS.

---

# 34. Ads

Gunakan:

**Google Mobile Ads / AdMob**

Format:

### Rewarded Ads

Untuk:

```text
+Life
2X Coins
Hint
```

### Interstitial

Ditampilkan secara terkendali setelah beberapa level.

Hindari iklan yang mengganggu gameplay.

---

# 35. Analytics

Opsional MVP.

Future:

**Firebase Analytics**

Event:

```text
game_started
chapter_started
level_started
level_completed
quiz_answered
achievement_unlocked
rewarded_ad
```

---

# 36. Crash Reporting

Future production:

**Firebase Crashlytics**

Untuk mengetahui error aplikasi setelah dirilis.

---

# 37. Audio

Audio lokal:

```text
assets/audio/
├── correct.mp3
├── wrong.mp3
├── level_complete.mp3
├── click.mp3
└── achievement.mp3
```

Engine hanya memanggil event audio.

---

# 38. Flutter Project Structure

```text
lib/
│
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── bootstrap.dart
│
├── core/
│   ├── config/
│   ├── database/
│   ├── storage/
│   ├── services/
│   ├── theme/
│   └── utils/
│
├── engine/
│   ├── chapter/
│   ├── lesson/
│   ├── quiz/
│   ├── level/
│   ├── progression/
│   ├── rewards/
│   ├── lives/
│   ├── streak/
│   ├── achievements/
│   └── daily_challenge/
│
├── features/
│   ├── onboarding/
│   ├── home/
│   ├── chapters/
│   ├── lesson/
│   ├── quiz/
│   ├── result/
│   ├── profile/
│   ├── achievements/
│   ├── daily_challenge/
│   └── settings/
│
├── models/
│   ├── chapter.dart
│   ├── lesson.dart
│   ├── question.dart
│   ├── level.dart
│   ├── player.dart
│   └── achievement.dart
│
├── repositories/
│   ├── content_repository.dart
│   ├── progress_repository.dart
│   └── player_repository.dart
│
└── main.dart
```

Assets:

```text
assets/
│
├── content/
│   ├── history_id/
│   ├── coding_mobile/
│   └── cooking/
│
├── brands/
│   ├── history/
│   ├── coding/
│   └── cooking/
│
└── audio/
```

---

# 39. Separation of Concerns

Architecture wajib mengikuti:

```text
UI
↓
Provider
↓
Service / Use Case
↓
Repository
↓
Database / JSON
```

Contoh:

```text
QuizScreen
     ↓
QuizProvider
     ↓
QuizEngine
     ↓
ContentRepository
     ↓
questions.json
```

QuizScreen tidak membaca JSON secara langsung.

---

# 40. Game Factory

Buat komponen:

```text
GameBootstrap
```

Saat aplikasi berjalan:

```text
Start App
   ↓
Read Flavor
   ↓
Load GameConfig
   ↓
Load Brand Pack
   ↓
Load Content Pack
   ↓
Initialize Database
   ↓
Initialize Game Engine
   ↓
Run Flutter App
```

Dengan demikian satu engine dapat menjalankan game berbeda.

---

# 41. Produk Pertama

Flavor:

```text
history
```

Package:

```text
com.company.jelajahnusantara
```

Content:

```text
history_id
```

Brand:

```text
history
```

Output:

**Jelajah Nusantara**

---

# 42. Produk Kedua

Tidak membuat project Flutter baru.

Cukup tambahkan:

```text
content/coding_mobile/

brands/coding/
```

Config:

```text
GAME_ID=coding_mobile
```

Package:

```text
com.company.codingquest
```

Build:

```text
flutter build appbundle --flavor coding
```

Output:

**Coding Quest**

---

# 43. Produk Ketiga

Content:

```text
cooking
```

Brand:

```text
cooking
```

Package:

```text
com.company.cookingquest
```

Output:

**Cooking Quest**

Core Flutter:

**tetap sama.**

---

# 44. Monetization Architecture

Ads configuration juga harus terpisah per produk.

```text
configs/
├── history.json
├── coding.json
└── cooking.json
```

Setiap aplikasi dapat mempunyai:

```text
AdMob App ID
Banner ID
Interstitial ID
Rewarded ID
```

secara independen.

---

# 45. MVP Development

Jangan langsung membuat 100 level.

Development pertama:

```text
1 Game
1 Chapter
10 Levels
±30 Questions
```

Fitur:

- Home
- Chapter
- Lesson
- Quiz
- Multiple Choice
- True/False
- Result
- XP
- Coin
- Lives
- Progress
- Streak
- Achievement
- Offline storage
- Ads

Setelah stabil baru memperbanyak konten.

---

# 46. MVP Screen

Minimal:

```text
Splash
Onboarding
Home
Chapter
Level
Lesson
Quiz
Answer Feedback
Result
Profile
Achievement
Daily Challenge
Settings
```

---

# 47. Phase 2 — Content Factory

Setelah engine stabil, buat sistem:

```text
CONTENT BUILDER
      ↓
Game Information
      ↓
Chapter
      ↓
Lesson
      ↓
Questions
      ↓
Achievement
      ↓
EXPORT CONTENT PACK
```

Output:

```text
game_config.json
chapters.json
levels.json
lessons.json
questions.json
achievements.json
```

Kemudian file tersebut langsung dapat digunakan EduQuest Engine.

---

# 48. Phase 3 — Web Admin

Future architecture:

```text
Laravel Admin / CMS
          ↓
Create Game
          ↓
Create Chapter
          ↓
Create Lesson
          ↓
Generate Quiz
          ↓
Manage Assets
          ↓
Export Content Pack
          ↓
Flutter EduQuest
```

Dengan ini produksi game tidak lagi membutuhkan perubahan source code Flutter.

---

# 49. Future AI Content Generator

Tahap lanjutan dapat menggunakan AI:

```text
TOPIC

"Belajar HTML Pemula"

       ↓

AI

       ↓

10 Chapters
100 Lessons
500 Questions
Achievements

       ↓

Human Review

       ↓

CONTENT PACK
```

AI hanya membantu produksi konten; engine tetap sama.

---

# 50. Acceptance Criteria — Game

Game dianggap siap ketika pengguna dapat:

```text
Install
↓
Open
↓
Play Without Login
↓
Read Lesson
↓
Answer Quiz
↓
Receive XP
↓
Receive Coins
↓
Unlock Level
↓
Close App
↓
Open Again
↓
Progress Still Available
```

---

# 51. Acceptance Criteria — Reusable Engine

Ini merupakan acceptance criteria terpenting.

Engine dianggap berhasil apabila developer dapat membuat **game kedua** dengan:

1. Tidak mengubah Core Engine.
2. Membuat Content Pack baru.
3. Membuat Branding Pack baru.
4. Membuat Flavor baru.
5. Menentukan package name baru.
6. Menentukan AdMob configuration baru.
7. Menjalankan Flutter build.
8. Menghasilkan AAB aplikasi baru.
9. Menginstal aplikasi secara independen.
10. Seluruh gameplay berjalan menggunakan konten baru.

Jika membuat game kedua masih membutuhkan modifikasi besar pada gameplay source code, maka reusable architecture dianggap **belum berhasil**.

---

# 52. Definition of Done

Target akhir:

```text
                     EDUQUEST
                 FLUTTER ENGINE
                       │
        ┌──────────────┼──────────────┐
        ↓              ↓              ↓
     HISTORY         CODING         COOKING
        ↓              ↓              ↓
   Content Pack    Content Pack    Content Pack
        ↓              ↓              ↓
    Brand Pack      Brand Pack      Brand Pack
        ↓              ↓              ↓
      Flavor          Flavor          Flavor
        ↓              ↓              ↓
       AAB             AAB             AAB
        ↓              ↓              ↓
  Google Play     Google Play     Google Play
```

**Prinsip utama proyek:**

> **Build the engine once. Create the content many times.**

Produk pertama adalah **Jelajah Nusantara**, tetapi aset teknis utama yang dibangun adalah **EduQuest Flutter Engine**.