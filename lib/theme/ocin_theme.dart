import 'package:material_ui/material_ui.dart';

abstract final class OcinColors {
  // Palet "Warm Aether" cozy: langit malam hangat, emas & terakota lembut.
  static const navy = Color(0xFF0F141C);
  static const navySoft = Color(0xFF1B2330);
  static const indigo = Color(0xFFE5A93C);
  static const lilac = Color(0xFFF2C879);
  static const cream = Color(0xFF131923);
  static const surface = Color(0xFF1E2634);
  static const surfaceWarm = Color(0xFF242B38);
  static const peach = Color(0xFFD97757);
  static const mint = Color(0xFF9DB4D8);
  static const amber = Color(0xFFE5A93C);
  static const brown = Color(0xFFC08A5E);

  // Teks & garis.
  static const ink = Color(0xFFF5F3EF);
  static const muted = Color(0xFFA0AEC0);
  static const line = Color(0xFF2D3748);

  // Bahan baru untuk arah "Cozy Observatory · Jurnal Pilot Bintang".
  static const paper = Color(0xFF27221B);
  static const paperDeep = Color(0xFF1E1A15);
  static const paperInk = Color(0xFFF4EADB);
  static const paperMuted = Color(0xFFB9AC99);
  static const paperLine = Color(0xFF473D30);
  static const glass = Color(0xFF1D2735);
  static const glassSoft = Color(0x24FFFFFF);
  static const night = Color(0xFF0A1020);
  static const sky = Color(0xFF5E86C6);
}

/// Transisi halaman "airlock": konten muncul seperti pintu kabin terbuka.
class AirlockPageTransitionsBuilder extends PageTransitionsBuilder {
  const AirlockPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: CurvedAnimation(parent: curved, curve: const Interval(0.0, 0.7)),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.075, 0.025),
          end: Offset.zero,
        ).animate(curved),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.975, end: 1).animate(curved),
          child: child,
        ),
      ),
    );
  }
}

class OcinTheme {
  static ThemeData get light {
    const scheme = ColorScheme.dark(
      primary: OcinColors.amber,
      onPrimary: Color(0xFF2A1D05),
      primaryContainer: Color(0xFF4E3520),
      onPrimaryContainer: Color(0xFFF6E3CD),
      secondary: OcinColors.peach,
      onSecondary: Color(0xFF2A0F08),
      secondaryContainer: Color(0xFF4A2A1C),
      onSecondaryContainer: Color(0xFFF7D9C8),
      tertiary: OcinColors.mint,
      onTertiary: Color(0xFF16233A),
      tertiaryContainer: Color(0xFF2B3A52),
      onTertiaryContainer: Color(0xFFD9E5F8),
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF3A0B0A),
      errorContainer: Color(0xFF5C1A18),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: OcinColors.cream,
      onSurface: OcinColors.ink,
      surfaceDim: OcinColors.navy,
      surfaceBright: Color(0xFF2A2432),
      surfaceContainerLowest: Color(0xFF0D1117),
      surfaceContainerLow: Color(0xFF1A2028),
      surfaceContainer: OcinColors.surface,
      surfaceContainerHigh: Color(0xFF262F3D),
      surfaceContainerHighest: Color(0xFF2F3846),
      onSurfaceVariant: OcinColors.muted,
      outline: Color(0xFF7D7064),
      outlineVariant: OcinColors.line,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: OcinColors.ink,
      onInverseSurface: OcinColors.cream,
      inversePrimary: Color(0xFF6B4A10),
      surfaceTint: OcinColors.amber,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: OcinColors.cream,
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
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: OcinColors.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: OcinColors.amber,
          foregroundColor: const Color(0xFF2A1D05),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 0,
          shadowColor: OcinColors.amber.withValues(alpha: 0.5),
          textStyle: const TextStyle(
            fontFamily: 'Fredoka',
            fontWeight: FontWeight.w600,
            fontVariations: [FontVariation('wght', 600)],
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: OcinColors.lilac,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: OcinColors.ink,
          side: const BorderSide(color: OcinColors.line, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: OcinColors.surfaceWarm,
        selectedColor: OcinColors.amber.withValues(alpha: 0.22),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: OcinColors.ink,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        indicatorColor: OcinColors.amber.withValues(alpha: 0.16),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? OcinColors.amber
                : OcinColors.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: 'Nunito',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            fontVariations: const [FontVariation('wght', 700)],
            color: states.contains(WidgetState.selected)
                ? OcinColors.amber
                : OcinColors.muted,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: OcinColors.surfaceWarm,
        contentTextStyle: const TextStyle(
          fontFamily: 'Nunito',
          color: OcinColors.ink,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: OcinColors.line),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: OcinColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: OcinColors.line),
        ),
        titleTextStyle: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: OcinColors.ink,
        ),
        contentTextStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 14,
          height: 1.5,
          color: OcinColors.muted,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: OcinColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: OcinColors.surface,
      ),
      dividerTheme: const DividerThemeData(color: OcinColors.line, space: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: OcinColors.amber,
        linearTrackColor: OcinColors.line,
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: OcinColors.amber,
        thumbColor: OcinColors.amber,
        inactiveTrackColor: OcinColors.line,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AirlockPageTransitionsBuilder(),
          TargetPlatform.iOS: AirlockPageTransitionsBuilder(),
          TargetPlatform.linux: AirlockPageTransitionsBuilder(),
          TargetPlatform.macOS: AirlockPageTransitionsBuilder(),
          TargetPlatform.windows: AirlockPageTransitionsBuilder(),
        },
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: OcinColors.surfaceWarm,
        hintStyle: const TextStyle(color: OcinColors.muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: OcinColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: OcinColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: OcinColors.amber, width: 1.8),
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
