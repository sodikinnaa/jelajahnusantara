# PRD: Monetisasi AdMob Layer (Non-Visual — V2 Roadmap)

> [!IMPORTANT]
> **KEPUTUSAN FINAL PEMILIK PRODUK:**
> **Fitur Monetisasi Iklan (AdMob) DITUNDA SEPENUHNYA KE VERSI 2 (V2 ROADMAP).**
> - Pada **Versi 1 (V1)**, game dirilis **100% TANPA IKLAN** (`adsEnabled: false`).
> - Build V1 TIDAK mengintegrasikan SDK Google Mobile Ads, TIDAK menginisialisasi iklan, TIDAK memuat berkas konfigurasi iklan (`ads.json`), dan TIDAK memerlukan AdMob App ID di `AndroidManifest.xml`.
> - Dokumen ini berfungsi sebagai spesifikasi teknis dan cetak biru arsitektur untuk pengerjaan di Versi 2.

---

## 1. Tujuan Fitur (Rencana Versi 2)
Menyediakan layer integrasi periklanan menggunakan Google Mobile Ads SDK (AdMob) yang terisolasi rapi dari core gameplay. Mengelola penayangan **Rewarded Ads** (penambahan +1 Nyawa atau Koin ganda) dan **Interstitial Ads** (iklan layar penuh yang muncul secara terkontrol setelah menyelesaikan beberapa level), dengan konfigurasi ID iklan yang independen per produk/flavor.

## 2. Alur Sistem Konkret (Rencana V2)
1. Pada startup V2, `AdsService` menginisialisasi AdMob SDK di latar belakang (hanya jika ada koneksi internet dan `adsEnabled == true`).
2. `AdsService` melakukan *pre-loading* untuk iklan Rewarded Ad agar siap ditayangkan seketika saat dibutuhkan.
3. **Alur Rewarded Ad (Isi Ulang Nyawa V2):**
   - Pengguna menekan tombol "Tonton Iklan (+1 Nyawa)" pada modal Nyawa Habis (hanya aktif di V2).
   - `AdsService.showRewardedAd()` menampilkan iklan video AdMob.
   - Jika pengguna menonton hingga tuntas: Callback `onUserEarnedReward` dipicu -> Sistem menambahkan 1 nyawa ke SQLite dan mencatat event di `reward_ledger`.
   - Jika pengguna menutup iklan sebelum selesai: Tidak ada reward yang diberikan.
4. **Alur Interstitial Ad (Transisi Level V2):**
   - Setiap kali pemain menyelesaikan level, penghitung `completedLevelsSinceLastAd` bertambah.
   - Jika nilai mencapai ambang batas (misal: setiap 3 level selesai): `AdsService.showInterstitialAd()` ditampilkan sebelum transisi ke peta level.

## 3. Aturan & Invariants
- **Invariant 1 (Kepatuhan V1):** Pada Versi 1, `adsEnabled` bernilai `false`. Core engine tidak boleh mencoba menginisialisasi atau memanggil iklan dalam keadaan apa pun.
- **Invariant 2:** **Akses Pembelajaran Harus Bebas Iklan:** Pada V2, iklan DILARANG KERAS muncul di tengah-tengah membaca materi *Lesson* atau saat kuis sedang berlangsung.
- **Invariant 3:** Seluruh fitur game harus tetap 100% dapat diselesaikan tanpa mewajibkan pemain menonton iklan (iklan bersifat sukarela / opsional).
- **Invariant 4:** **Kepatuhan Kebijakan Google Play Families & Anak:** Jika produk ditargetkan untuk anak atau keluarga (usia 12+ / keluarga), seluruh permintaan iklan wajib menyertakan flag `tagForChildDirectedTreatment(true)` dan mematuhi batasan privasi COPPA.

## 4. Data Contract (Fields & Relasi Nyata — Rencana V2)

### Konfigurasi AdMob per Flavor: `assets/configs/{flavor}_ads.json` (V2)
```json
{
  "flavor": "history",
  "admobEnabled": true,
  "interstitialInterval": 3,
  "testMode": true,
  "adUnitIds": {
    "banner": "ca-app-pub-3940256099942544/6300978111",
    "interstitial": "ca-app-pub-3940256099942544/1033173712",
    "rewarded": "ca-app-pub-3940256099942544/5224354917"
  }
}
```

### AndroidManifest Configuration (Native per Flavor — Hanya di V2)
```xml
<!-- Hanya ditambahkan pada build V2 -->
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="${admobAppId}"/>
```

## 5. Edge Cases
- **Pemain sedang offline di V2 saat menekan tombol "Tonton Iklan":** Sistem langsung menampilkan pemberitahuan ramah: "Koneksi internet diperlukan untuk memuat iklan", tanpa crash aplikasi.
- **Kegagalan memuat iklan (*Ad Load Failed / No Fill*):** Sistem menangani event `onAdFailedToLoad` secara elegan dan mencatat log tanpa memblokir antarmuka pengguna.

## 6. Dependency
- `google_mobile_ads` Flutter package (hanya di V2).
- `ILivesRepository` & `IRewardLedgerRepository`.
- `game_config.json` (flag `adsEnabled: false` di V1, `true` di V2).

## 7. Deterministic Given / When / Then Acceptance Tests

### Skenario 1: Verifikasi V1 Bebas Iklan (V1 Acceptance)
- **Given** aplikasi berjalan pada build V1 (`adsEnabled == false`).
- **When** pemain membuka aplikasi dan bermain kuis hingga tamat.
- **Then** tidak ada SDK iklan yang diinisialisasi, tidak ada network request ke server AdMob, dan antarmuka tidak memunculkan tombol/iklan apa pun.

### Skenario 2: Penambahan Nyawa dari Rewarded Ad (Rencana V2 Acceptance)
- **Given** aplikasi berjalan pada build V2 (`adsEnabled == true`), saldo nyawa pemain adalah 0, dan iklan Rewarded berhasil dimuat.
- **When** pemain menonton iklan video berhadiah hingga tuntas.
- **Then** callback reward terpicu, saldo nyawa bertambah menjadi 1, dan modal dialog tertutup.

## 8. MVP vs Future Staging
- **Requested MVP Scope (konep.md):** Menyebutkan opsi Rewarded Ads (+Life) dan Interstitial.
- **Keputusan Rekonsiliasi:**
  - *Versi 1 (MVP Rilis):* 100% TANPA IKLAN (`adsEnabled: false`). Fokus pada stabilitas core educational loop.
  - *Versi 2 (Roadmap):* Integrasi penuh Google Mobile Ads SDK dan monetisasi per flavor.

## 9. Unresolved Decisions (Usulan Terbuka)
- **Frekuensi Interstitial di V2:** Berapa level sekali iklan interstitial dimunculkan pada V2? (*Usulan:* Setiap 3 atau 4 level sekali agar tidak mengganggu kenyamanan pengguna).
