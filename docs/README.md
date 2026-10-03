# EduQuest Engine — Dokumentasi & Indeks Arsitektur

Repositori ini memuat spesifikasi teknis lengkap, *Product Requirements Document* (PRD) per fitur, arsitektur modular Flutter, dan manifest mockup desain visual untuk **EduQuest Engine — Jelajah Nusantara**.

---

## 📚 Dokumen Inti
- [Umbrella PRD](prd.md) — Visi produk, audience, scope engine V1, risiko store approval (Families & Repetitive Content), dan usulan keputusan terbuka.
- [Validasi PRD & Keputusan V1 No Ads](reviews/prd-validation-v1.md) — Hasil validasi kelayakan kontrak PRD, rekonsiliasi keputusan final V1 tanpa iklan, koreksi kontradiksi, dan acceptance tests.
- [Arsitektur Flutter Modular](architecture/flutter-modular.md) — Struktur folder domain vs data/DI, content versioning, generic quiz handlers, reward ledger, AdMob manifest per flavor (V2), dan AAB bundletool guide.
- [Mockup Manifest & Visual Assets](../mockup/README.md) — Galeri mockup gambar nyata hasil generasi AI, manifest 15 fitur, dan prompt reproduksi dengan catatan desain V1.
- [Laporan Verifikasi Dokumen & Link](verification.md) — Laporan pengujian otomatis integritas link, status kuota gambar, dan verifikasi acceptance criteria.

---

## 🗺️ Matriks Feature → PRD → Mockup → Fase Rilis

| No | Feature ID | Nama Fitur | Kategori | Dokumen PRD | Mockup / Prompt Desain | Fase Rilis Engine |
|---|---|---|---|---|---|---|
| 1 | `onboarding` | Onboarding & Profil Awal | Screen (Visual) | [PRD Onboarding](features/onboarding/prd.md) | [Mockup Image](../mockup/onboarding.jpg) | Fase 1 (MVP V1) |
| 2 | `home` | Home Dashboard | Screen (Visual) | [PRD Home](features/home/prd.md) | [Mockup Image](../mockup/home.jpg) | Fase 1 (MVP V1) |
| 3 | `chapter_navigation` | Navigasi Chapter & Peta Level | Screen (Visual) | [PRD Chapter Navigation](features/chapter_navigation/prd.md) | [Mockup Image](../mockup/chapter_navigation.jpg) | Fase 1 (MVP V1) |
| 4 | `lesson` | Materi Pembelajaran (Lesson) | Screen (Visual) | [PRD Lesson](features/lesson/prd.md) | [Prompt](../mockup/prompts/lesson.txt) | Fase 1 (MVP V1) |
| 5 | `quiz` | Kuis MCQ, True/False & Feedback | Screen (Visual) | [PRD Quiz](features/quiz/prd.md) | [Prompt](../mockup/prompts/quiz.txt) | Fase 1 (MVP V1) |
| 6 | `result` | Layar Hasil (Result) & Rewards | Screen (Visual) | [PRD Result](features/result/prd.md) | [Prompt](../mockup/prompts/result.txt) | Fase 1 (MVP V1) |
| 7 | `lives` | Sistem Nyawa (Lives & Heart) | Screen/Dialog (Visual) | [PRD Lives](features/lives/prd.md) | [Prompt](../mockup/prompts/lives.txt) | Fase 2 (Gamifikasi V1) |
| 8 | `streak` | Daily Streak & Hadiah Harian | Screen/Dialog (Visual) | [PRD Streak](features/streak/prd.md) | [Prompt](../mockup/prompts/streak.txt) | Fase 2 (Gamifikasi V1) |
| 9 | `achievement` | Sistem Pencapaian (Achievements) | Screen (Visual) | [PRD Achievement](features/achievement/prd.md) | [Prompt](../mockup/prompts/achievement.txt) | Fase 2 (Gamifikasi V1) |
| 10 | `daily_challenge` | Tantangan Harian (Daily Challenge)| Screen/Dialog (Visual) | [PRD Daily Challenge](features/daily_challenge/prd.md) | [Prompt](../mockup/prompts/daily_challenge.txt) | Fase 2 (Gamifikasi V1) |
| 11 | `profile` | Profil Pemain & Statistik | Screen (Visual) | [PRD Profile](features/profile/prd.md) | [Prompt](../mockup/prompts/profile.txt) | Fase 2 (Requested MVP V1) |
| 12 | `settings` | Pengaturan & Audio Control | Screen (Visual) | [PRD Settings](features/settings/prd.md) | [Prompt](../mockup/prompts/settings.txt) | Fase 1 (MVP V1) |
| 13 | `offline` | Offline Storage & Persistence | Konsep Data (Non-Visual) | [PRD Offline](features/offline/prd.md) | [Prompt](../mockup/prompts/offline.txt) | Fase 1 (MVP Foundation V1) |
| 14 | `bootstrap` | Bootstrap & Multi-Flavor Config | Konsep Arsitektur (Non-Visual)| [PRD Bootstrap](features/bootstrap/prd.md) | [Prompt](../mockup/prompts/bootstrap.txt) | Fase 1 (MVP Foundation V1) |
| 15 | `ads` | Monetisasi AdMob Layer | Konsep Alur (Non-Visual) | [PRD Ads](features/ads/prd.md) | [Prompt](../mockup/prompts/ads.txt) | **Fase V2 (Roadmap)** |

> *Catatan Keputusan V1 No Ads:* Sesuai keputusan final user, Versi 1 dirilis **100% TANPA IKLAN** (`adsEnabled: false`). Seluruh fitur pada Fase 1 dan Fase 2 beroperasi penuh tanpa SDK AdMob. Pengerjaan integrasi iklan dialihkan ke Fase V2 (Roadmap Masa Depan).
