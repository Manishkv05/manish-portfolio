import 'package:material_ui/material_ui.dart';

/// Design tokens for the whole site.
class AppColors {
  static const bg = Color(0xFF06080F);
  static const bgSoft = Color(0xFF0B0F1A);
  static const surface = Color(0xFF0F1523);
  static const surfaceHi = Color(0xFF161E31);
  static const line = Color(0x1FFFFFFF);
  static const lineStrong = Color(0x33FFFFFF);

  static const text = Color(0xFFF2F5FA);
  static const textDim = Color(0xFF9AA6BD);
  static const textFaint = Color(0xFF5E6A82);

  /// Teal — pulled from the shirt in the portrait.
  static const teal = Color(0xFF2EE6C5);

  /// Flutter-ish blue.
  static const blue = Color(0xFF54C5F8);

  /// Warm accent for contrast.
  static const amber = Color(0xFFFFB86B);
  static const rose = Color(0xFFFF7A9C);
  static const violet = Color(0xFF8B7CFF);

  static const gradient = LinearGradient(
    colors: [teal, blue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Breakpoints + helpers.
class Responsive {
  static double width(BuildContext c) => MediaQuery.sizeOf(c).width;
  static bool isMobile(BuildContext c) => width(c) < 720;
  static bool isTablet(BuildContext c) => width(c) >= 720 && width(c) < 1100;
  static bool isDesktop(BuildContext c) => width(c) >= 1100;

  /// Pick a value for mobile / tablet / desktop.
  static T pick<T>(
    BuildContext c, {
    required T mobile,
    T? tablet,
    required T desktop,
  }) {
    final w = width(c);
    if (w < 720) return mobile;
    if (w < 1100) return tablet ?? desktop;
    return desktop;
  }

  /// Horizontal page padding.
  static double gutter(BuildContext c) =>
      pick(c, mobile: 22.0, tablet: 40.0, desktop: 72.0);
}

/// Max content width.
const double kMaxContent = 1240;

class AppText {
  static const _sans = 'SpaceGrotesk';
  static const _mono = 'JetBrainsMono';
  static const _serif = 'InstrumentSerif';

  static List<FontVariation> _w(double w) => [FontVariation('wght', w)];

  static TextStyle display(
    double size, {
    Color color = AppColors.text,
    double weight = 700,
    double height = 0.95,
    double spacing = -0.03,
  }) {
    return TextStyle(
      fontFamily: _sans,
      fontSize: size,
      height: height,
      color: color,
      letterSpacing: size * spacing,
      fontWeight: _fw(weight),
      fontVariations: _w(weight),
    );
  }

  static TextStyle serif(
    double size, {
    Color color = AppColors.text,
    bool italic = true,
    double height = 0.95,
  }) {
    return TextStyle(
      fontFamily: _serif,
      fontSize: size,
      height: height,
      color: color,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      letterSpacing: -size * 0.01,
    );
  }

  static TextStyle body(
    double size, {
    Color color = AppColors.textDim,
    double weight = 400,
    double height = 1.6,
  }) {
    return TextStyle(
      fontFamily: _sans,
      fontSize: size,
      height: height,
      color: color,
      fontWeight: _fw(weight),
      fontVariations: _w(weight),
    );
  }

  static TextStyle mono(
    double size, {
    Color color = AppColors.textDim,
    double weight = 500,
    double spacing = 0.08,
  }) {
    return TextStyle(
      fontFamily: _mono,
      fontSize: size,
      height: 1.4,
      color: color,
      letterSpacing: size * spacing,
      fontWeight: _fw(weight),
      fontVariations: _w(weight),
    );
  }

  static FontWeight _fw(double w) {
    final i = ((w.clamp(100, 900)) / 100).round();
    return FontWeight.values[(i - 1).clamp(0, 8)];
  }
}

ThemeData buildTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.teal,
      secondary: AppColors.blue,
      surface: AppColors.surface,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    fontFamily: 'SpaceGrotesk',
  );
}
