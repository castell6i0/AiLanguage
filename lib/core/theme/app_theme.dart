import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primarySoft,
      onPrimaryContainer: c.onPrimarySoft,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      secondaryContainer: c.surfaceSoft,
      onSecondaryContainer: c.onPrimarySoft,
      tertiary: c.blush,
      onTertiary: c.textPrimary,
      error: c.danger,
      onError: c.onPrimary,
      errorContainer: c.dangerSoft,
      onErrorContainer: c.onDangerSoft,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.surface,
      surfaceContainer: c.surfaceSoft,
      surfaceContainerHigh: c.surfaceSoft,
      surfaceContainerHighest: c.surfaceSoft,
      outline: c.line,
      outlineVariant: c.line,
      inverseSurface: c.textPrimary,
      onInverseSurface: c.surface,
      inversePrimary: c.primarySoft,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final body = GoogleFonts.nunitoTextTheme(base.textTheme)
        .apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    TextStyle heading(TextStyle? s, double size) => GoogleFonts.baloo2(
          textStyle: s,
          fontSize: size,
          fontWeight: FontWeight.w600,
          height: 1.15,
          color: c.textPrimary,
        );

    final text = body.copyWith(
      displaySmall: heading(body.displaySmall, 40),
      headlineMedium: heading(body.headlineMedium, 30),
      headlineSmall: heading(body.headlineSmall, 26),
      titleLarge: heading(body.titleLarge, 22),
      titleMedium: body.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
      bodyLarge: body.bodyLarge?.copyWith(fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
      bodyMedium: body.bodyMedium?.copyWith(
        fontSize: 15,
        height: 1.45,
        fontWeight: FontWeight.w500,
        color: c.textSecondary,
      ),
      bodySmall: body.bodySmall?.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: c.textMuted),
      labelLarge: body.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
      labelMedium: body.labelMedium?.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
    );

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.control),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      scaffoldBackgroundColor: c.background,
      textTheme: text,
      extensions: [c],
      splashFactory: InkSparkle.splashFactory,
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: c.surface,
        hoverColor: c.primarySoft.withValues(alpha: 0.4),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: text.bodyLarge?.copyWith(color: c.textMuted),
        prefixIconColor: c.textSecondary,
        suffixIconColor: c.textSecondary,
        border: border(c.line, 1.5),
        enabledBorder: border(c.line, 1.5),
        focusedBorder: border(c.primary, 2),
        errorBorder: border(c.danger, 1.5),
        focusedErrorBorder: border(c.danger, 2),
        errorStyle: text.bodySmall?.copyWith(color: c.danger),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primary,
        selectionColor: c.primary.withValues(alpha: 0.25),
        selectionHandleColor: c.primary,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.textPrimary,
        contentTextStyle: text.bodyLarge?.copyWith(color: c.surface),
        insetPadding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, Space.lg),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.control)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: c.textPrimary, borderRadius: BorderRadius.circular(12)),
        textStyle: text.bodySmall?.copyWith(color: c.surface),
      ),
    );
  }
}
