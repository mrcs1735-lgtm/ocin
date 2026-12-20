import 'package:material_ui/material_ui.dart';

abstract final class OcinColors {
  // Palet kosmik terinspirasi referensi "Above & Below".
  static const navy = Color(0xFF07051C);
  static const navySoft = Color(0xFF140A65);
  static const indigo = Color(0xFF7C6CF0);
  static const lilac = Color(0xFFB9A5FF);
  static const cream = Color(0xFF0B0826);
  static const surface = Color(0xFF191544);
  static const peach = Color(0xFFFF8FA8);
  static const mint = Color(0xFF4CC9F0);
  static const amber = Color(0xFFFFD166);
  static const brown = Color(0xFFC08A5E);

  // Teks & garis.
  static const ink = Color(0xFFFFFFFF);
  static const muted = Color(0xFFB9B2E8);
  static const line = Color(0xFF33306B);
}

class OcinTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: OcinColors.indigo,
        primary: OcinColors.indigo,
        onPrimary: Colors.white,
        secondary: OcinColors.peach,
        tertiary: OcinColors.mint,
        surface: OcinColors.cream,
        onSurface: OcinColors.ink,
        onSurfaceVariant: OcinColors.muted,
        outline: OcinColors.line,
      ),
      scaffoldBackgroundColor: Colors.transparent,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: OcinColors.ink),
        titleTextStyle: TextStyle(
          color: OcinColors.ink,
          fontFamily: 'Fredoka',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontVariations: [FontVariation('wght', 600)],
        ),
      ),
      cardTheme: CardThemeData(
        color: OcinColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(22)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: OcinColors.indigo,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
            fontVariations: [FontVariation('wght', 700)],
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: OcinColors.surface,
        elevation: 0,
        indicatorColor: OcinColors.lilac.withValues(alpha: 0.22),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? OcinColors.lilac
                : OcinColors.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            fontVariations: [FontVariation('wght', 700)],
          ),
        ),
      ),
      // Nunito untuk isi (bulat & enak dibaca), Fredoka untuk judul (lucu).
      textTheme: base.textTheme
          .apply(fontFamily: 'Nunito')
          .copyWith(
            displaySmall: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 30,
              fontWeight: FontWeight.w700,
              fontVariations: [FontVariation('wght', 700)],
              letterSpacing: -0.3,
              color: OcinColors.ink,
            ),
            titleLarge: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 21,
              fontWeight: FontWeight.w600,
              fontVariations: [FontVariation('wght', 600)],
              color: OcinColors.ink,
            ),
            titleMedium: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontVariations: [FontVariation('wght', 600)],
              color: OcinColors.ink,
            ),
            bodyMedium: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              fontVariations: [FontVariation('wght', 500)],
              height: 1.5,
              color: OcinColors.muted,
            ),
          ),
    );
  }
}
