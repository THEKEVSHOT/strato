import 'package:material_ui/material_ui.dart';

/// Color and type tokens translated from DESIGN.md.
///
/// DESIGN.md is web-authored: `rem` values are read as logical pixels
/// (1rem = 16). Its "no dark-mode toggle" rule is overridden by the app
/// requirement for a user-selectable, persisted theme — the section 6 dark
/// token values are used exactly as specified.
class StratoTokens extends ThemeExtension<StratoTokens> {
  const StratoTokens({
    required this.muted,
    required this.tertiary,
    required this.hairline,
    required this.fieldBorder,
    required this.skeleton,
    required this.surfaceAlt,
    required this.fieldError,
  });

  /// Steel Gray (light) / Ash Gray (dark): helper and metadata text.
  final Color muted;

  /// Whisper Gray (light) / Mist Gray (dark): tertiary text.
  final Color tertiary;

  /// Hairline Gray (light) / Charcoal Veil (dark): 1px dividers.
  final Color hairline;

  /// Overcast Gray (light) / Slate Stroke (dark): input borders.
  final Color fieldBorder;

  /// Skeleton Gray (light) / Loading Charcoal (dark): placeholders.
  final Color skeleton;

  /// Off-White (light) / Obsidian Surface (dark): subtle surface fill.
  final Color surfaceAlt;

  /// Form Error Red (light) / Soft Coral (dark): field-level errors.
  final Color fieldError;

  static const light = StratoTokens(
    muted: Color(0xFF666666),
    tertiary: Color(0xFF999999),
    hairline: Color(0xFFE0E0E0),
    fieldBorder: Color(0xFFCCCCCC),
    skeleton: Color(0xFFF0F0F0),
    surfaceAlt: Color(0xFFF5F5F5),
    fieldError: Color(0xFFB00020),
  );

  static const dark = StratoTokens(
    muted: Color(0xFF8A8A8A),
    tertiary: Color(0xFF6A6A6A),
    hairline: Color(0xFF2A2A2A),
    fieldBorder: Color(0xFF3A3A3A),
    skeleton: Color(0xFF1A1A1A),
    surfaceAlt: Color(0xFF141414),
    fieldError: Color(0xFFFF8A8A),
  );

  @override
  StratoTokens copyWith({
    Color? muted,
    Color? tertiary,
    Color? hairline,
    Color? fieldBorder,
    Color? skeleton,
    Color? surfaceAlt,
    Color? fieldError,
  }) {
    return StratoTokens(
      muted: muted ?? this.muted,
      tertiary: tertiary ?? this.tertiary,
      hairline: hairline ?? this.hairline,
      fieldBorder: fieldBorder ?? this.fieldBorder,
      skeleton: skeleton ?? this.skeleton,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      fieldError: fieldError ?? this.fieldError,
    );
  }

  @override
  StratoTokens lerp(StratoTokens? other, double t) {
    if (other == null) return this;
    return StratoTokens(
      muted: Color.lerp(muted, other.muted, t)!,
      tertiary: Color.lerp(tertiary, other.tertiary, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      fieldBorder: Color.lerp(fieldBorder, other.fieldBorder, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      fieldError: Color.lerp(fieldError, other.fieldError, t)!,
    );
  }
}

extension StratoContext on BuildContext {
  StratoTokens get stratoTokens =>
      Theme.of(this).extension<StratoTokens>() ?? StratoTokens.light;
}

abstract final class StratoTheme {
  static const _displayFamily = 'Oswald';
  static const _bodyFamily = 'Hind';

  static TextStyle _display(double size, Color color, {double tracking = 0}) {
    return TextStyle(
      fontFamily: _displayFamily,
      // The bundled Oswald font tops out at 700; use its heaviest weight.
      fontVariations: const [FontVariation('wght', 700)],
      fontWeight: FontWeight.w700,
      fontSize: size,
      height: 1.1,
      letterSpacing: tracking,
      color: color,
    );
  }

  static TextStyle _body(
    double size,
    Color color, {
    FontWeight weight = FontWeight.w400,
    double tracking = 0,
  }) {
    return TextStyle(
      fontFamily: _bodyFamily,
      fontWeight: weight,
      fontSize: size,
      height: 1.6,
      letterSpacing: tracking,
      color: color,
    );
  }

  static TextTheme _textTheme(Color primary, Color muted) {
    return TextTheme(
      displayLarge: _display(32, primary, tracking: 1.6),
      headlineMedium: _display(24, primary, tracking: 1.2),
      titleLarge: _display(20, primary, tracking: 1),
      titleMedium: _display(16, primary, tracking: 0.8),
      bodyLarge: _body(16, primary),
      bodyMedium: _body(15, primary),
      bodySmall: _body(15, muted),
      // Hind 600 is the single weight exception DESIGN.md allows (labels).
      labelLarge: _body(14, primary, weight: FontWeight.w600, tracking: 1.12),
      labelMedium: _body(12, muted, weight: FontWeight.w600, tracking: 0.96),
    );
  }

  static ThemeData light() {
    const tokens = StratoTokens.light;
    const ink = Color(0xFF111111);
    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: ink,
      onPrimary: const Color(0xFFFFFFFF),
      secondary: const Color(0xFF333333),
      onSecondary: const Color(0xFFFFFFFF),
      surface: const Color(0xFFFFFFFF),
      onSurface: ink,
      onSurfaceVariant: tokens.muted,
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: tokens.surfaceAlt,
      surfaceContainer: tokens.skeleton,
      outline: tokens.fieldBorder,
      outlineVariant: tokens.hairline,
      error: const Color(0xFFD32F2F),
      onError: const Color(0xFFFFFFFF),
    );
    return _base(scheme, tokens);
  }

  static ThemeData dark() {
    const tokens = StratoTokens.dark;
    const bone = Color(0xFFE8E6E3);
    final scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: const Color(0xFFF5F5F5),
      onPrimary: const Color(0xFF000000),
      secondary: const Color(0xFFCFCDC9),
      onSecondary: const Color(0xFF000000),
      surface: const Color(0xFF000000),
      onSurface: bone,
      onSurfaceVariant: tokens.muted,
      surfaceContainerLowest: const Color(0xFF000000),
      surfaceContainerLow: tokens.surfaceAlt,
      surfaceContainer: tokens.skeleton,
      outline: tokens.fieldBorder,
      outlineVariant: tokens.hairline,
      error: const Color(0xFFFF6B6B),
      onError: const Color(0xFF000000),
    );
    return _base(scheme, tokens);
  }

  static ThemeData _base(ColorScheme scheme, StratoTokens tokens) {
    final isDark = scheme.brightness == Brightness.dark;
    final textTheme = _textTheme(scheme.onSurface, tokens.muted);
    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: _bodyFamily,
      textTheme: textTheme,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        toolbarHeight: 90,
        centerTitle: true,
        titleTextStyle: _display(20, scheme.onSurface, tracking: 2.8),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          // Dark submit buttons are Obsidian with a bone outline (DESIGN.md 6.4);
          // light ones are solid Ink Black.
          backgroundColor: isDark ? tokens.surfaceAlt : scheme.primary,
          foregroundColor: isDark ? const Color(0xFFE8E6E3) : scheme.onPrimary,
          elevation: 0,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
            side: isDark
                ? const BorderSide(color: Color(0xFFE8E6E3))
                : BorderSide.none,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: tokens.hairline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
          textStyle: textTheme.labelLarge,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2),
          side: BorderSide(color: tokens.hairline),
        ),
      ),
      dividerTheme: DividerThemeData(color: tokens.hairline, thickness: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: tokens.surfaceAlt,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : tokens.muted,
          ),
        ),
      ),
    );
  }
}
