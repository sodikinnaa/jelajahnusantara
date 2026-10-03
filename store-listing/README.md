# Jelajah Nusantara - Google Play Store Listing Assets

This directory contains the necessary assets for the Google Play Store listing of the **Jelajah Nusantara** application (Language: Indonesian).

## Assets Status

- [x] **Texts** (`metadata/listing-id.json`, `metadata/listing-id.txt`)
  - Title: 17/30 chars
  - Short description: 79/80 chars
  - Full description: 1274/4000 chars
  - Actual V1 claims included: Offline, lesson, sejarah, MCQ, true_false, XP, coin, nyawa, progress, tanpa iklan.
- [x] **Icon** (`icon_512.png`)
  - Size: 512x512, under 1MB.
  - Reused from `assets/brands/history/app_identity/android/play_store_512.png`.
- [x] **Feature Graphic** (`feature_graphic.jpg`)
  - Size: 1024x500, under 15MB.
  - Generated using Imagen model based on provided brand identity, cropped.
- [x] **Screenshots - Phone** (4/4+)
  - Actual UI captures from Flutter Widget Test engine (logical 360x640, DPR 3).
- [x] **Screenshots - Tablet 7 inch** (4/4+)
  - Actual UI captures from Flutter Widget Test engine (logical 600x1066.666, DPR 1.8).
- [x] **Screenshots - Tablet 10 inch** (4/4+)
  - Actual UI captures from Flutter Widget Test engine (logical 900x1600, DPR 1.2).
- [ ] **Video** (NOT_PROVIDED)
  - Optional, not required.

## Upload Instructions & Validation Report
1. **Store Listing Text**: Copy from `metadata/listing-id.txt`. Length limits validated.
2. **Graphics**: Upload `icon_512.png` and `feature_graphic.jpg`. Format, size, and dimensions validated.
3. **Screenshots**: Upload images from `screenshots/phone`, `screenshots/tablet7`, and `screenshots/tablet10` to their respective sections in Play Console.
   * **Note**: These screenshots are exact 1080x1920 (9:16) UI renders from Flutter tests, not physical device camera captures.

## Readiness & Licensing
- All mandatory texts, graphics, and screenshots are **ready** for use.
- **Blockers**: None. All pending requirements from the previous iteration have been resolved via Flutter test rendering.
- **Licence**: Unknown (Not explicitly defined for these generated assets). Low-res caveats apply.
