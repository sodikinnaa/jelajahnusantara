import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/engine/engine_api.dart';
import '../../common/providers_util.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_views.dart';
import '../../widgets/brand_icon.dart';
import '../../widgets/game_button.dart';
import '../../widgets/navigation_widgets.dart';
import '../../widgets/stat_widgets.dart';
import 'controllers/settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.delete_forever_rounded,
          size: 44,
          color: context.brand.red,
        ),
        title: const Text('Hapus semua data?', textAlign: TextAlign.center),
        content: const Text(
          'Semua progres, koin, XP, bintang, dan pencapaian akan dihapus '
          'permanen dari perangkat ini. Tindakan ini tidak bisa dibatalkan.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: context.brand.red),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(settingsControllerProvider.notifier).resetGameData();
    } catch (_) {
      if (context.mounted) {
        showGameSnack(context, 'Gagal menghapus data. Coba lagi.');
      }
      return;
    }
    if (context.mounted) context.go('/onboarding');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = context.brand;
    final settings = ref.watch(settingsControllerProvider);
    final notifier = ref.read(settingsControllerProvider.notifier);
    final info = ref.watch(contentInfoProvider);
    return Scaffold(
      appBar: gameAppBar(
        context,
        title: 'Pengaturan',
        onBack: () => goBackOr(context, '/home'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CardPanel(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  key: const ValueKey('switch-music'),
                  secondary: const _SettingIcon(
                    IconSlots.settingsMusic,
                    Icons.music_note_rounded,
                  ),
                  title: const Text('Musik'),
                  subtitle: const Text('Belum ada musik latar di V1'),
                  value: settings.music,
                  onChanged: notifier.setMusic,
                ),
                SwitchListTile(
                  key: const ValueKey('switch-sfx'),
                  secondary: const _SettingIcon(
                    IconSlots.settingsSound,
                    Icons.volume_up_rounded,
                  ),
                  title: const Text('Efek Suara'),
                  value: settings.soundFx,
                  onChanged: notifier.setSoundFx,
                ),
                SwitchListTile(
                  key: const ValueKey('switch-haptics'),
                  secondary: const _SettingIcon(
                    IconSlots.settingsVibrate,
                    Icons.vibration_rounded,
                  ),
                  title: const Text('Getar'),
                  value: settings.haptics,
                  onChanged: notifier.setHaptics,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _SectionTitle(
            icon: Icons.info_rounded,
            slot: IconSlots.settingsAbout,
            title: 'Tentang Aplikasi',
          ),
          info.when(
            data: (i) => _AboutCard(info: i),
            loading: () => const LoadingView(),
            error: (e, _) => CardPanel(
              onTap: () => ref.invalidate(contentInfoProvider),
              child: Text(
                '${ErrorView.describe(e)} (ketuk untuk mencoba lagi)',
              ),
            ),
          ),
          const SizedBox(height: 16),
          const _SectionTitle(
            icon: Icons.receipt_long_rounded,
            slot: IconSlots.settingsLicense,
            title: 'Lisensi Aset',
          ),
          CardPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Efek suara: Kenney Interface Sounds & Music Jingles',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 2),
                Text('Lisensi CC0 (domain publik) — kenney.nl'),
                SizedBox(height: 8),
                Text(
                  'Ilustrasi di aplikasi ini dibuat dari bentuk, ikon, dan '
                  'emoji bawaan; belum ada aset ilustrasi berlisensi.',
                  style: TextStyle(fontSize: 12),
                ),
                SizedBox(height: 8),
                Text(
                  'Ikon antarmuka: gambar konsep demo dari EduQuest Design '
                  'Kit v1.0 — bukan aset produksi final; lisensi/asal gambar '
                  'perlu dikonfirmasi.',
                  style: TextStyle(fontSize: 12),
                ),
                SizedBox(height: 8),
                Text(
                  'Tanpa iklan di V1',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GameButton(
            label: 'Hapus Data Permainan',
            variant: GameButtonVariant.red,
            icon: Icons.delete_forever_rounded,
            onPressed: () => _confirmReset(context, ref),
          ),
          const SizedBox(height: 8),
          Text(
            'Menghapus semua progres di perangkat ini.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: b.navyLight),
          ),
        ],
      ),
    );
  }
}

/// Settings row icon: brand-pack art (30 dp) when the slot is configured,
/// otherwise the default-size Material [fallback].
class _SettingIcon extends StatelessWidget {
  const _SettingIcon(this.slot, this.fallback);
  final String slot;
  final IconData fallback;

  @override
  Widget build(BuildContext context) => BrandIcon(
    slot,
    fallback: fallback,
    size: context.brand.iconAsset(slot) == null ? 24 : 30,
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.slot,
    required this.title,
  });
  final IconData icon;
  final String slot;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Row(
      children: [
        BrandIcon(
          slot,
          fallback: icon,
          fallbackColor: context.brand.navy,
          size: context.brand.iconAsset(slot) == null ? 24 : 30,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 17,
              color: context.brand.navy,
            ),
          ),
        ),
      ],
    ),
  );
}

class _AboutCard extends StatelessWidget {
  const _AboutCard({required this.info});
  final ContentInfo info;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final provisional = info.policyStatus != 'approved';
    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(k, style: const TextStyle(fontSize: 13)),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              v,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    return CardPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row('Aplikasi', info.appName),
          row('Versi engine', info.engineVersion),
          row('Paket konten', info.contentPackId),
          row('Versi konten', '${info.contentVersion}'),
          row('Skema', info.schemaVersion),
          row(
            'Tinjauan konten',
            info.review.isApproved
                ? 'Disetujui'
                : 'Menunggu tinjauan ahli (${info.review.status})',
          ),
          row('Status gameplay', info.policyStatus),
          if (info.issues.isNotEmpty)
            row('Catatan konten', '${info.issues.length} masalah terdeteksi'),
          if (provisional) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: b.parchment,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: b.gold),
              ),
              child: const Text(
                'Nilai gameplay (ambang lulus, hadiah main ulang, regenerasi '
                'nyawa, biaya isi ulang) adalah nilai DEMO sementara, belum '
                'disetujui.',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
          const SizedBox(height: 8),
          const InfoChip(icon: Icons.block_rounded, label: 'Tanpa iklan'),
        ],
      ),
    );
  }
}
