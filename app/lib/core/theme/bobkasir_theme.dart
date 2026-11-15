import 'package:flutter/material.dart';

@immutable
class BobKasirColors extends ThemeExtension<BobKasirColors> {
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color text;
  final Color muted;
  final Color border;
  final Color divider;
  final Color accent;
  final Color onAccent;
  final Color danger;
  final Color onDanger;
  final Color success;
  final Color warning;

  const BobKasirColors({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.text,
    required this.muted,
    required this.border,
    required this.divider,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.onDanger,
    required this.success,
    required this.warning,
  });

  static const light = BobKasirColors(
    bg: Color(0xFFF6F1EA),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEBE3D8),
    text: Color(0xFF2B1D14),
    muted: Color(0xFF635145),
    border: Color(0xFF806D60),
    divider: Color(0xFFDFD5C8),
    accent: Color(0xFF9E3E16),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFB42318),
    onDanger: Color(0xFFFFFFFF),
    success: Color(0xFF1E6B43),
    warning: Color(0xFF8A4E00),
  );

  static const dark = BobKasirColors(
    bg: Color(0xFF181310),
    surface: Color(0xFF241D19),
    surfaceAlt: Color(0xFF302620),
    text: Color(0xFFF5EDE4),
    muted: Color(0xFFB8A798),
    border: Color(0xFF948273),
    divider: Color(0xFF3B3029),
    accent: Color(0xFFF08A5D),
    onAccent: Color(0xFF181310),
    danger: Color(0xFFFF7A6B),
    onDanger: Color(0xFF181310),
    success: Color(0xFF49B675),
    warning: Color(0xFFF5A623),
  );

  @override
  BobKasirColors copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? text,
    Color? muted,
    Color? border,
    Color? divider,
    Color? accent,
    Color? onAccent,
    Color? danger,
    Color? onDanger,
    Color? success,
    Color? warning,
  }) {
    return BobKasirColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  BobKasirColors lerp(ThemeExtension<BobKasirColors>? other, double t) {
    if (other is! BobKasirColors) return this;
    return BobKasirColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

class BobKasirRadii {
  const BobKasirRadii._();

  static const double card = 12.0;
  static const double button = 8.0;
  static const double input = 8.0;
  static const double badge = 6.0;

  static final BorderRadius cardRadius = BorderRadius.circular(card);
  static final BorderRadius buttonRadius = BorderRadius.circular(button);
  static final BorderRadius inputRadius = BorderRadius.circular(input);
  static final BorderRadius badgeRadius = BorderRadius.circular(badge);
}

class BobKasirTextStyles {
  const BobKasirTextStyles._();

  static TextStyle tabular([TextStyle? style]) {
    final base = style ?? const TextStyle();
    return base.copyWith(
      fontFeatures: [
        ...?base.fontFeatures,
        const FontFeature.tabularFigures(),
      ],
    );
  }
}

class BobKasirTheme {
  const BobKasirTheme._();

  static const String fontFamily = 'Plus Jakarta Sans';
  static const String monoFontFamily = 'JetBrains Mono';

  static ThemeData light() => _buildTheme(BobKasirColors.light, Brightness.light);
  static ThemeData dark() => _buildTheme(BobKasirColors.dark, Brightness.dark);

  static ThemeData _buildTheme(BobKasirColors colors, Brightness brightness) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: colors.onAccent,
      secondary: colors.accent,
      onSecondary: colors.onAccent,
      error: colors.danger,
      onError: colors.onDanger,
      surface: colors.surface,
      onSurface: colors.text,
      outline: colors.border,
      outlineVariant: colors.divider,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: colors.bg,
      colorScheme: colorScheme,
      extensions: [colors],
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BobKasirRadii.cardRadius,
          side: BorderSide(color: colors.border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BobKasirRadii.buttonRadius,
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.accent,
          side: BorderSide(color: colors.border, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BobKasirRadii.buttonRadius,
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderRadius: BobKasirRadii.inputRadius,
          borderSide: BorderSide(color: colors.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BobKasirRadii.inputRadius,
          borderSide: BorderSide(color: colors.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BobKasirRadii.inputRadius,
          borderSide: BorderSide(color: colors.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BobKasirRadii.inputRadius,
          borderSide: BorderSide(color: colors.danger, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
      ),
    );
  }
}
