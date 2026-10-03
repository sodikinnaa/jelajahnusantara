import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/di/providers.dart';
import '../../../core/theme/brand_theme.dart';
import '../../common/format.dart';
import '../../theme/app_theme.dart';
import '../../widgets/decor.dart';
import '../../widgets/game_button.dart';
import '../../widgets/stat_widgets.dart';
import 'controllers/onboarding_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _Slide {
  const _Slide(this.glyph, this.title, this.body);
  final String glyph;
  final String title;
  final String body;
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  final _nickname = TextEditingController();
  int _page = 0;

  static const _slides = [
    _Slide(
      '🧭',
      'Selamat Datang, Petualang!',
      'Bersiaplah menjelajahi Nusantara dan mengenal sejarah serta budaya '
          'Indonesia.',
    ),
    _Slide(
      '📖',
      'Belajar & Kuis',
      'Baca materi singkat di setiap level, lalu uji pemahamanmu lewat kuis '
          'seru.',
    ),
    _Slide(
      '🏆',
      'Kumpulkan Koin, XP & Nyawa',
      'Jawab dengan benar untuk mendapat XP dan koin. Jaga nyawamu dan raih '
          'bintang tiga di setiap level!',
    ),
  ];

  int get _pageCount => _slides.length + 1;

  @override
  void dispose() {
    _pages.dispose();
    _nickname.dispose();
    super.dispose();
  }

  void _next() {
    _pages.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final ok = await ref
        .read(onboardingControllerProvider.notifier)
        .submit(_nickname.text);
    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final isForm = _page == _slides.length;
    return Scaffold(
      body: AdventureBackdrop(
        showScenery: false,
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  height: 48,
                  child: isForm
                      ? null
                      : TextButton(
                          onPressed: () => _pages.animateToPage(
                            _slides.length,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                          ),
                          child: Text(
                            'Lewati',
                            style: TextStyle(
                              color: b.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (p) => setState(() => _page = p),
                  children: [
                    for (final s in _slides) _SlidePage(slide: s),
                    _ProfileForm(controller: _nickname, onSubmit: _submit),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _pageCount; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _page ? 22 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: i == _page ? b.gold : Colors.white70,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: b.navy, width: 1.5),
                        ),
                      ),
                  ],
                ),
              ),
              if (!isForm)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
                  child: GameButton(
                    label: 'Lanjut',
                    variant: GameButtonVariant.green,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: _next,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlidePage extends StatelessWidget {
  const _SlidePage({required this.slide});
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        children: [
          Container(
            width: 150,
            height: 150,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: b.cream,
              shape: BoxShape.circle,
              border: Border.all(color: b.gold, width: 5),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 10),
              ],
            ),
            child: Text(slide.glyph, style: const TextStyle(fontSize: 72)),
          ),
          const SizedBox(height: 24),
          CardPanel(
            color: b.cream,
            child: Column(
              children: [
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: b.navy,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  slide.body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileForm extends ConsumerWidget {
  const _ProfileForm({required this.controller, required this.onSubmit});
  final TextEditingController controller;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = context.brand;
    final state = ref.watch(onboardingControllerProvider);
    final notifier = ref.read(onboardingControllerProvider.notifier);
    final config = ref.watch(engineProvider).config;
    final brand = ref.watch(brandThemeProvider);
    final ids = config.policy.onboarding.avatarIds;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: CardPanel(
        color: b.cream,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Siapa namamu, Petualang?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: b.navy,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              maxLength: 20,
              textInputAction: TextInputAction.done,
              onChanged: (_) => notifier.clearError(),
              onSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                labelText: 'Nama panggilan',
                hintText: config.policy.onboarding.defaultNickname,
                errorText: state.error,
                errorMaxLines: 3,
                prefixIcon: const Icon(Icons.badge_rounded),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pilih avatar',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 14,
              runSpacing: 12,
              children: [
                for (var i = 0; i < ids.length; i++)
                  _AvatarChoice(
                    key: ValueKey('avatar-${ids[i]}'),
                    avatar: avatarFor(brand, ids[i], index: i),
                    selected: state.avatarId == ids[i],
                    onTap: () => notifier.selectAvatar(ids[i]),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            GameButton(
              label: 'Mulai Petualangan',
              large: true,
              busy: state.submitting,
              onPressed: state.submitting ? null : onSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarChoice extends StatelessWidget {
  const _AvatarChoice({
    super.key,
    required this.avatar,
    required this.selected,
    required this.onTap,
  });
  final BrandAvatar avatar;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: avatar.name,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 76,
          child: Column(
            children: [
              AvatarBadge(avatar: avatar, size: 64, selected: selected),
              const SizedBox(height: 4),
              Text(
                avatar.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
