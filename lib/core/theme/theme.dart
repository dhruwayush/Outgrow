import 'package:flutter/material.dart';

/// Colours that carry meaning in Outgrow and have no slot in [ColorScheme].
///
/// Green leaves are clean days and amber leaves are slips, everywhere in the
/// app. Neither is used for anything else.
@immutable
class LeafColors extends ThemeExtension<LeafColors> {
  final Color clean;
  final Color cleanSoft;
  final Color slip;
  final Color slipSoft;
  final Color onSlipSoft;

  /// Unfilled parts of a ring or chart.
  final Color track;

  const LeafColors({
    required this.clean,
    required this.cleanSoft,
    required this.slip,
    required this.slipSoft,
    required this.onSlipSoft,
    required this.track,
  });

  static const light = LeafColors(
    clean: Color(0xFF459F6E),
    cleanSoft: Color(0xFFDDEBDE),
    slip: Color(0xFFC07A10),
    slipSoft: Color(0xFFFAEBCB),
    onSlipSoft: Color(0xFF7A4B06),
    track: Color(0xFFD5DFD3),
  );

  static const dark = LeafColors(
    clean: Color(0xFF4DA876),
    cleanSoft: Color(0xFF27402F),
    slip: Color(0xFFCF8E22),
    slipSoft: Color(0xFF3D3118),
    onSlipSoft: Color(0xFFF2CF8A),
    track: Color(0xFF34463A),
  );

  @override
  LeafColors copyWith() => this;

  @override
  LeafColors lerp(LeafColors? other, double t) {
    if (other == null) return this;
    return LeafColors(
      clean: Color.lerp(clean, other.clean, t)!,
      cleanSoft: Color.lerp(cleanSoft, other.cleanSoft, t)!,
      slip: Color.lerp(slip, other.slip, t)!,
      slipSoft: Color.lerp(slipSoft, other.slipSoft, t)!,
      onSlipSoft: Color.lerp(onSlipSoft, other.onSlipSoft, t)!,
      track: Color.lerp(track, other.track, t)!,
    );
  }
}

extension OutgrowTheme on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  LeafColors get leaves => Theme.of(this).extension<LeafColors>()!;
  Color get muted => colors.onSurfaceVariant;

  /// Large text is on, so decoration should give its space to words.
  bool get hasLargeText => MediaQuery.textScalerOf(this).scale(10) > 13;
}

class AppTheme {
  /// Full-bleed background for the calm moments: breathing, urges, milestones.
  static const deepForest = Color(0xFF1C4531);
  static const onDeepForest = Color(0xFFF2F8F1);
  static const onDeepForestMuted = Color(0xFFBCD6C4);
  static const deepForestLeaf = Color(0xFF8CCBA3);

  static const double cardRadius = 24;
  static const double gutter = 20;

  /// Keeps line lengths and controls sensible on tablets and foldables.
  static const double maxContentWidth = 560;

  static ThemeData get lightTheme => _build(
        const ColorScheme.light(
          primary: Color(0xFF2C6B48),
          onPrimary: Colors.white,
          primaryContainer: Color(0xFFDDEBDE),
          onPrimaryContainer: Color(0xFF2C6B48),
          secondaryContainer: Color(0xFFDDEBDE),
          onSecondaryContainer: Color(0xFF2C6B48),
          tertiaryContainer: Color(0xFFDDEBDE),
          onTertiaryContainer: Color(0xFF2C6B48),
          surface: Color(0xFFF2F6EF),
          onSurface: Color(0xFF17291F),
          onSurfaceVariant: Color(0xFF52665A),
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: Colors.white,
          surfaceContainer: Colors.white,
          surfaceContainerHigh: Colors.white,
          surfaceContainerHighest: Color(0xFFE5ECE2),
          outline: Color(0xFF7F9186),
          outlineVariant: Color(0xFFD5DFD3),
          error: Color(0xFFB3372B),
          onError: Colors.white,
        ),
        LeafColors.light,
      );

  static ThemeData get darkTheme => _build(
        const ColorScheme.dark(
          primary: Color(0xFF8CCBA3),
          onPrimary: Color(0xFF0E2417),
          primaryContainer: Color(0xFF27402F),
          onPrimaryContainer: Color(0xFF8CCBA3),
          secondaryContainer: Color(0xFF27402F),
          onSecondaryContainer: Color(0xFF8CCBA3),
          tertiaryContainer: Color(0xFF27402F),
          onTertiaryContainer: Color(0xFF8CCBA3),
          surface: Color(0xFF101A14),
          onSurface: Color(0xFFE9F1EA),
          onSurfaceVariant: Color(0xFFA3B8AA),
          surfaceContainerLowest: Color(0xFF1B2921),
          surfaceContainerLow: Color(0xFF1B2921),
          surfaceContainer: Color(0xFF16221B),
          surfaceContainerHigh: Color(0xFF1B2921),
          surfaceContainerHighest: Color(0xFF26372D),
          outline: Color(0xFF7F9186),
          outlineVariant: Color(0xFF34463A),
          error: Color(0xFFF2A198),
          onError: Color(0xFF3B0D08),
        ),
        LeafColors.dark,
      );

  static ThemeData _build(ColorScheme scheme, LeafColors leaves) {
    final text = _textTheme(scheme);
    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    const buttonSize = Size(48, 52);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: 'Manrope',
      textTheme: text,
      extensions: [leaves],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
        elevation: 0,
        titleTextStyle: text.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(cardRadius)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          side: BorderSide(color: scheme.outline),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: text.labelLarge),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.all(16),
        enabledBorder: inputBorder(scheme.outline),
        focusedBorder: inputBorder(scheme.primary, 2),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        selectedColor: scheme.primary,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        showCheckmark: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected) ? scheme.onSurface : scheme.onSurfaceVariant,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1, thickness: 1),
    );
  }

  /// Gabarito's round strokes echo the logo, so it carries headings and
  /// numbers. Manrope does the reading and the controls.
  static TextTheme _textTheme(ColorScheme scheme) {
    TextStyle display(double size, {FontWeight weight = FontWeight.w700, double height = 1.12}) => TextStyle(
          fontFamily: 'Gabarito',
          fontSize: size,
          fontWeight: weight,
          height: height,
          letterSpacing: -0.2,
          color: scheme.onSurface,
        );
    TextStyle body(double size, FontWeight weight, {double height = 1.45, Color? color}) => TextStyle(
          fontFamily: 'Manrope',
          fontSize: size,
          fontWeight: weight,
          height: height,
          color: color ?? scheme.onSurface,
        );

    return TextTheme(
      displayLarge: display(72, height: 1),
      displayMedium: display(44, height: 1),
      headlineLarge: display(34),
      headlineMedium: display(28),
      headlineSmall: display(22, weight: FontWeight.w500),
      titleLarge: display(20, weight: FontWeight.w500, height: 1.2),
      titleMedium: body(16, FontWeight.w700),
      titleSmall: body(14, FontWeight.w700),
      bodyLarge: body(16, FontWeight.w400),
      bodyMedium: body(14, FontWeight.w400),
      bodySmall: body(13, FontWeight.w400, color: scheme.onSurfaceVariant),
      labelLarge: body(15, FontWeight.w700, height: 1.2),
      labelMedium: body(13, FontWeight.w600, height: 1.2),
      labelSmall: body(12, FontWeight.w600, height: 1.2),
    );
  }
}
