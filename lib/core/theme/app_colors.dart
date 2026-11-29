import 'package:material_ui/material_ui.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceSoft,
    required this.line,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.onPrimarySoft,
    required this.danger,
    required this.dangerSoft,
    required this.onDangerSoft,
    required this.success,
    required this.blush,
    required this.sun,
    required this.moon,
    required this.sparkle,
  });

  final Color background;
  final Color surface;
  final Color surfaceSoft;
  final Color line;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color onPrimarySoft;
  final Color danger;
  final Color dangerSoft;
  final Color onDangerSoft;
  final Color success;
  final Color blush;
  final Color sun;
  final Color moon;
  final Color sparkle;

  static const light = AppColors(
    background: Color(0xFFFAF7FF),
    surface: Color(0xFFFFFFFF),
    surfaceSoft: Color(0xFFF1EBFF),
    line: Color(0xFFE7DEFA),
    textPrimary: Color(0xFF2B2147),
    textSecondary: Color(0xFF5E5480),
    textMuted: Color(0xFF776D96),
    primary: Color(0xFF7152E6),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFEDE5FF),
    onPrimarySoft: Color(0xFF5A3DCB),
    danger: Color(0xFFC23A69),
    dangerSoft: Color(0xFFFFE6EF),
    onDangerSoft: Color(0xFFB0305C),
    success: Color(0xFF2E8F72),
    blush: Color(0xFFFFB3CF),
    sun: Color(0xFFF2A33A),
    moon: Color(0xFFFFE08A),
    sparkle: Color(0xFFCDBBFF),
  );

  static const dark = AppColors(
    background: Color(0xFF17122B),
    surface: Color(0xFF221B3D),
    surfaceSoft: Color(0xFF2D2550),
    line: Color(0xFF3A3163),
    textPrimary: Color(0xFFF4F0FF),
    textSecondary: Color(0xFFC9C0E8),
    textMuted: Color(0xFF9F96C0),
    primary: Color(0xFFB8A4FF),
    onPrimary: Color(0xFF1D1538),
    primarySoft: Color(0xFF342A5E),
    onPrimarySoft: Color(0xFFD9CCFF),
    danger: Color(0xFFFF9EC0),
    dangerSoft: Color(0xFF3D2142),
    onDangerSoft: Color(0xFFFFA9C8),
    success: Color(0xFF7FDDBE),
    blush: Color(0xFFFF9EC4),
    sun: Color(0xFFF2A33A),
    moon: Color(0xFFFFE08A),
    sparkle: Color(0xFFFFF3C4),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceSoft: l(surfaceSoft, other.surfaceSoft),
      line: l(line, other.line),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      primarySoft: l(primarySoft, other.primarySoft),
      onPrimarySoft: l(onPrimarySoft, other.onPrimarySoft),
      danger: l(danger, other.danger),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      onDangerSoft: l(onDangerSoft, other.onDangerSoft),
      success: l(success, other.success),
      blush: l(blush, other.blush),
      sun: l(sun, other.sun),
      moon: l(moon, other.moon),
      sparkle: l(sparkle, other.sparkle),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
