import 'package:flutter/material.dart';

import '../../core/theme/brand_theme.dart';

/// Exposes the active [BrandTheme] through [ThemeData] so plain widgets can
/// read brand colours with `context.brand`.
class BrandThemeExtension extends ThemeExtension<BrandThemeExtension> {
  const BrandThemeExtension(this.brand);
  final BrandTheme brand;

  @override
  BrandThemeExtension copyWith({BrandTheme? brand}) =>
      BrandThemeExtension(brand ?? this.brand);

  @override
  BrandThemeExtension lerp(
    covariant ThemeExtension<BrandThemeExtension>? other,
    double t,
  ) => (other is BrandThemeExtension && t >= 0.5) ? other : this;
}

extension BrandContext on BuildContext {
  BrandTheme get brand =>
      Theme.of(this).extension<BrandThemeExtension>()?.brand ??
      BrandTheme.fallback;
}

ThemeData buildAppTheme(BrandTheme b) {
  final scheme = ColorScheme.fromSeed(
    seedColor: b.navy,
    primary: b.navy,
    onPrimary: Colors.white,
    secondary: b.gold,
    onSecondary: b.textDark,
    error: b.red,
    surface: Colors.white,
    onSurface: b.textDark,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final text = base.textTheme.apply(
    bodyColor: b.textDark,
    displayColor: b.textDark,
  );
  return base.copyWith(
    scaffoldBackgroundColor: b.cream,
    textTheme: text.copyWith(
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: b.navy,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: b.navy,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: b.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: b.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: b.navyLight.withValues(alpha: 0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: b.navyLight.withValues(alpha: 0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: b.blue, width: 2),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? b.green : Colors.grey,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    extensions: [BrandThemeExtension(b)],
  );
}
