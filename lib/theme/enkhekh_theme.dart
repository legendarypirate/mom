import 'package:flutter/material.dart';

enum BabyTheme { unknown, girl, boy }

/// Every color in the app. The instance fields follow the baby's theme, the
/// static ones are the same in both themes.
class EnkhekhColors extends ThemeExtension<EnkhekhColors> {
  const EnkhekhColors({
    required this.fill,
    required this.strong,
    required this.tileText,
    required this.soft,
    required this.line,
    required this.hairline,
    required this.tabsBg,
    required this.tabsText,
    required this.track,
    required this.bar,
    required this.bg,
  });

  /// Main buttons, selected day, selected chip.
  final Color fill;

  /// Links, icons, active tab, accent text.
  final Color strong;
  final Color tileText;
  final Color soft;
  final Color line;
  final Color hairline;
  final Color tabsBg;
  final Color tabsText;
  final Color track;
  final Color bar;
  final Color bg;

  static const paper = Color(0xFFFFFFFF);
  static const ink = Color(0xFF342A3A);
  static const body = Color(0xFF574B5D);
  static const sub = Color(0xFF6B5F70);
  static const fieldBorder = Color(0xFFB79AA8);
  static const choiceBorder = Color(0xFFDCC6D0);
  static const hint = Color(0xFF756A7A);
  static const neutral = Color(0xFFF7F1F4);
  static const barrier = Color(0x80342A3A);

  static const danger = Color(0xFFB3303F);
  static const dangerText = Color(0xFF9B2F3C);
  static const dangerBody = Color(0xFF6A4047);
  static const dangerBg = Color(0xFFFFF3F3);
  static const dangerBorder = Color(0xFFF2C9CC);
  static const dangerLine = Color(0xFFF2D9DB);
  static const dangerOutline = Color(0xFFE3A6AC);

  static const good = Color(0xFF2E7A5C);
  static const goodText = Color(0xFF1F5C46);
  static const goodBody = Color(0xFF2F5548);
  static const goodBg = Color(0xFFEFFAF5);
  static const goodSoft = Color(0xFFE4F5EC);
  static const goodBorder = Color(0xFFCBE6DB);

  static const amberText = Color(0xFF7A5210);
  static const amberBg = Color(0xFFFFF4DF);
  static const amberBorder = Color(0xFFF0DDB4);
  static const dueDot = Color(0xFFB7791F);

  // Icon tiles.
  static const lavender = Color(0xFF6A57A6);
  static const lavenderBg = Color(0xFFF1ECFF);
  static const peach = Color(0xFFB4584B);
  static const peachBg = Color(0xFFFFF0E9);
  static const mintBg = Color(0xFFE9F8F1);
  static const sky = Color(0xFF2C6491);
  static const skyBg = Color(0xFFE7F4FF);

  // Swatches in the gender sheet and the login picture background.
  static const swatchUnknown = Color(0xFFF1C9D8);
  static const swatchGirl = Color(0xFFCF799D);
  static const swatchBoy = Color(0xFF6FA6D3);
  static const loginBg = Color(0xFFFDEBF1);

  static const pink = EnkhekhColors(
    fill: Color(0xFFA94F79),
    strong: Color(0xFF9A446B),
    tileText: Color(0xFF8E3D62),
    soft: Color(0xFFFFE9F0),
    line: Color(0xFFF4DFE8),
    hairline: Color(0xFFF8EBF1),
    tabsBg: Color(0xFFF8E3EB),
    tabsText: Color(0xFF6B4F60),
    track: Color(0xFFFBE3EC),
    bar: Color(0xFFCF799D),
    bg: Color(0xFFFFFAFC),
  );

  static const blue = EnkhekhColors(
    fill: Color(0xFF2F6E9E),
    strong: Color(0xFF2C6491),
    tileText: Color(0xFF2A5F8A),
    soft: Color(0xFFE7F4FF),
    line: Color(0xFFD9E7F2),
    hairline: Color(0xFFE6F0F8),
    tabsBg: Color(0xFFD9EAF7),
    tabsText: Color(0xFF4F6070),
    track: Color(0xFFDCECF8),
    bar: Color(0xFF6FA6D3),
    bg: Color(0xFFF8FBFF),
  );

  factory EnkhekhColors.of(BabyTheme theme) => theme == BabyTheme.boy ? blue : pink;

  // LEGACY: removed once every screen is redesigned.
  Color get primary => bar;
  Color get soft2 => bg;
  Color get accent => bar;
  // END LEGACY

  @override
  EnkhekhColors copyWith() => this;

  @override
  EnkhekhColors lerp(covariant EnkhekhColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return EnkhekhColors(
      fill: mix(fill, other.fill),
      strong: mix(strong, other.strong),
      tileText: mix(tileText, other.tileText),
      soft: mix(soft, other.soft),
      line: mix(line, other.line),
      hairline: mix(hairline, other.hairline),
      tabsBg: mix(tabsBg, other.tabsBg),
      tabsText: mix(tabsText, other.tabsText),
      track: mix(track, other.track),
      bar: mix(bar, other.bar),
      bg: mix(bg, other.bg),
    );
  }

  static final _dialogButton = TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: nunito(16, 24, 800));

  ThemeData material() {
    final scheme = ColorScheme.fromSeed(
      seedColor: fill,
      primary: fill,
      onPrimary: paper,
      secondary: strong,
      surface: paper,
      onSurface: ink,
      onSurfaceVariant: sub,
      surfaceContainerHigh: paper,
      surfaceContainerHighest: neutral,
      primaryContainer: soft,
      onPrimaryContainer: strong,
      outline: fieldBorder,
      outlineVariant: line,
      error: danger,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      fontFamily: 'Nunito',
      extensions: [this],
      datePickerTheme: DatePickerThemeData(
        backgroundColor: paper,
        surfaceTintColor: Colors.transparent,
        headerHeadlineStyle: nunito(22, 30, 800),
        headerHelpStyle: nunito(15, 22, 700, sub),
        weekdayStyle: nunito(14, 21, 700, sub),
        dayStyle: nunito(16, 22, 700),
        cancelButtonStyle: _dialogButton,
        confirmButtonStyle: _dialogButton,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: paper,
        helpTextStyle: nunito(15, 22, 700, sub),
        dialBackgroundColor: neutral,
        cancelButtonStyle: _dialogButton,
        confirmButtonStyle: _dialogButton,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: nunito(15, 22, 700, paper),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

extension EnkhekhContext on BuildContext {
  EnkhekhColors get colors => Theme.of(this).extension<EnkhekhColors>() ?? EnkhekhColors.pink;
}

/// Text style from the design: size and line height in pixels, weight 500–800.
TextStyle nunito(double size, double line, int weight, [Color color = EnkhekhColors.ink]) => TextStyle(
      fontFamily: 'Nunito',
      fontSize: size,
      height: line / size,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: FontWeight.values[weight ~/ 100 - 1],
      letterSpacing: 0,
      color: color,
    );
