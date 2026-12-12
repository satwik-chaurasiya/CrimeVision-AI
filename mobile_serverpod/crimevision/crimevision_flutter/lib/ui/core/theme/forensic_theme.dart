// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// 4/8dp spacing rhythm tokens across components, sections, and adaptive pages.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Breakpoint separating compact phone UI from expanded tablet/landscape UI.
  static const double expandedBreakpoint = 600;

  /// Maximum readable content width on large screens.
  static const double maxReadableWidth = 880;
}

/// Semantic forensic palette supporting both dark (default) and light themes.
@immutable
class ForensicColors extends ThemeExtension<ForensicColors> {
  const ForensicColors({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgElevated,
    required this.borderSubtle,
    required this.textPrimary,
    required this.textSecondary,
    required this.brandPrimary,
    required this.onBrandPrimary,
    required this.accentAmber,
    required this.dangerRed,
    required this.successGreen,
    required this.accentCyan,
    required this.accentPurple,
  });

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgElevated;
  final Color borderSubtle;
  final Color textPrimary;
  final Color textSecondary;
  final Color brandPrimary;
  final Color onBrandPrimary;
  final Color accentAmber;
  final Color dangerRed;
  final Color successGreen;
  final Color accentCyan;
  final Color accentPurple;

  static const dark = ForensicColors(
    bgCanvas: Color(0xFF020617),
    bgSurface: Color(0xFF0F172A),
    bgElevated: Color(0xFF1B2336),
    borderSubtle: Color(0xFF334155),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFF94A3B8),
    brandPrimary: Color(0xFF3B82F6),
    onBrandPrimary: Color(0xFFFFFFFF),
    accentAmber: Color(0xFFF59E0B),
    dangerRed: Color(0xFFEF4444),
    successGreen: Color(0xFF22C55E),
    accentCyan: Color(0xFF06B6D4),
    accentPurple: Color(0xFFA78BFA),
  );

  static const light = ForensicColors(
    bgCanvas: Color(0xFFF8FAFC),
    bgSurface: Color(0xFFFFFFFF),
    bgElevated: Color(0xFFE9EEF6),
    borderSubtle: Color(0xFFCBD5E1),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    brandPrimary: Color(0xFF1E40AF),
    onBrandPrimary: Color(0xFFFFFFFF),
    accentAmber: Color(0xFFB45309),
    dangerRed: Color(0xFFDC2626),
    successGreen: Color(0xFF15803D),
    accentCyan: Color(0xFF0E7490),
    accentPurple: Color(0xFF6D28D9),
  );

  @override
  ForensicColors copyWith({
    Color? bgCanvas,
    Color? bgSurface,
    Color? bgElevated,
    Color? borderSubtle,
    Color? textPrimary,
    Color? textSecondary,
    Color? brandPrimary,
    Color? onBrandPrimary,
    Color? accentAmber,
    Color? dangerRed,
    Color? successGreen,
    Color? accentCyan,
    Color? accentPurple,
  }) {
    return ForensicColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgElevated: bgElevated ?? this.bgElevated,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      brandPrimary: brandPrimary ?? this.brandPrimary,
      onBrandPrimary: onBrandPrimary ?? this.onBrandPrimary,
      accentAmber: accentAmber ?? this.accentAmber,
      dangerRed: dangerRed ?? this.dangerRed,
      successGreen: successGreen ?? this.successGreen,
      accentCyan: accentCyan ?? this.accentCyan,
      accentPurple: accentPurple ?? this.accentPurple,
    );
  }

  @override
  ForensicColors lerp(ThemeExtension<ForensicColors>? other, double t) {
    if (other is! ForensicColors) return this;
    return ForensicColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      onBrandPrimary: Color.lerp(onBrandPrimary, other.onBrandPrimary, t)!,
      accentAmber: Color.lerp(accentAmber, other.accentAmber, t)!,
      dangerRed: Color.lerp(dangerRed, other.dangerRed, t)!,
      successGreen: Color.lerp(successGreen, other.successGreen, t)!,
      accentCyan: Color.lerp(accentCyan, other.accentCyan, t)!,
      accentPurple: Color.lerp(accentPurple, other.accentPurple, t)!,
    );
  }
}

extension ForensicThemeContext on BuildContext {
  ForensicColors get forensicColors =>
      Theme.of(this).extension<ForensicColors>() ?? ForensicColors.dark;
}

/// Builds light and dark Material 3 themes aligned with UI/UX Pro Max contrast & touch rules.
abstract final class ForensicTheme {
  static TextStyle mono(
    BuildContext context, {
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
  }) {
    final c = color ?? context.forensicColors.textPrimary;
    return GoogleFonts.firaCode(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: c,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final tokens = isDark ? ForensicColors.dark : ForensicColors.light;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.brandPrimary,
      onPrimary: tokens.onBrandPrimary,
      secondary: tokens.accentCyan,
      onSecondary: Colors.white,
      error: tokens.dangerRed,
      onError: Colors.white,
      surface: tokens.bgSurface,
      onSurface: tokens.textPrimary,
      surfaceContainerHighest: tokens.bgElevated,
      outline: tokens.borderSubtle,
    );

    final baseText = ThemeData(brightness: brightness).textTheme;
    final textTheme = GoogleFonts.firaSansTextTheme(baseText).copyWith(
      headlineSmall: GoogleFonts.firaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: tokens.textPrimary,
        height: 1.3,
      ),
      titleMedium: GoogleFonts.firaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: tokens.textPrimary,
        height: 1.35,
      ),
      bodyLarge: GoogleFonts.firaSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: tokens.textPrimary,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.firaSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: tokens.textPrimary,
        height: 1.45,
      ),
      bodySmall: GoogleFonts.firaSans(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        color: tokens.textSecondary,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.firaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: tokens.textPrimary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.bgCanvas,
      textTheme: textTheme,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.bgSurface,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: tokens.bgSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: tokens.borderSubtle),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.bgElevated,
        labelStyle: TextStyle(color: tokens.textSecondary),
        hintStyle: TextStyle(color: tokens.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.brandPrimary, width: 1.8),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.brandPrimary,
          foregroundColor: tokens.onBrandPrimary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.textPrimary,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: tokens.borderSubtle),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.bgSurface,
        indicatorColor: tokens.brandPrimary.withValues(alpha: 0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.firaSans(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? tokens.brandPrimary : tokens.textSecondary,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: tokens.bgSurface,
        indicatorColor: tokens.brandPrimary.withValues(alpha: 0.2),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.bgElevated,
        contentTextStyle: TextStyle(color: tokens.textPrimary),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
