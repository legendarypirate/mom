import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

enum BabyTheme { unknown, girl, boy }

/// Every color in the app. The instance fields follow the baby's theme, the
/// static ones are the same in both themes.
class EnkhekhColors extends ThemeExtension<EnkhekhColors> {
  const EnkhekhColors({
    required this.ink,
    required this.sub,
    required this.strong,
    required this.fill,
    required this.field,
    required this.glass,
    required this.glassLine,
    required this.tile,
    required this.tabsBg,
    required this.track,
    required this.bar,
    required this.nav,
    required this.choice,
    required this.sheet,
    required this.sheetEdge,
    required this.tint,
    required this.barrier,
    required this.page,
    required this.glow,
    required this.petals,
    required this.pictureLabel,
  });

  /// Titles and body text. The only color for text straight on the page.
  final Color ink;

  /// Secondary text, placeholder, inactive tab.
  final Color sub;

  /// Links, arrows, active tab, accent text.
  final Color strong;

  /// Main buttons, selected day, selected chip, icons on tiles.
  final Color fill;

  /// Border of inputs and empty checkboxes.
  final Color field;

  /// See-through card, from the top left to the bottom right.
  final List<Color> glass;
  final Color glassLine;

  /// Icon and date tiles, the active menu item.
  final Color tile;
  final Color tabsBg;

  /// Progress track, lines inside cards.
  final Color track;
  final Color bar;
  final Color nav;

  /// Border of a choice that is not selected.
  final Color choice;

  /// Pop-up background, from top to bottom. Solid.
  final List<Color> sheet;
  final Color sheetEdge;

  /// On pop-ups: picker rows, neutral buttons, the selected choice.
  final Color tint;
  final Color barrier;

  /// Page background, from top to bottom, with three soft lights on it.
  final List<Color> page;
  final List<Color> glow;
  final List<Color> petals;

  /// Behind the text on the baby's picture.
  final Color pictureLabel;

  static const paper = Color(0xFFFFFFFF);
  static const tabOn = Color(0xEBFFFAFC);
  static const input = Color(0xB3FFFAFC);
  static const box = Color(0x99FFFAFC);

  /// Cards and choices on a pop-up that are not selected.
  static const light = Color(0x73FFFFFF);

  static const danger = Color(0xFFB3303F);
  static const dangerText = Color(0xFF9B2F3C);
  /// The same red, a little darker, to stay readable on glass.
  static const dangerOnGlass = Color(0xFF8C2632);
  static const dangerBody = Color(0xFF6A4047);
  static const dangerBg = Color(0xFFFFECEE);
  static const dangerBorder = Color(0xFFD98A93);
  static const dangerLine = Color(0xFFE9B9BF);
  static const dangerOutline = Color(0xFFC9727C);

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

  // Swatches in the gender sheet.
  static const swatchUnknown = Color(0xFFF1C9D8);
  static const swatchGirl = Color(0xFFCF799D);
  static const swatchBoy = Color(0xFF6FA6D3);

  static const pink = EnkhekhColors(
    ink: Color(0xFF5E1A3E),
    sub: Color(0xFF6B2C4C),
    strong: Color(0xFF8A2A58),
    fill: Color(0xFFA33A6C),
    field: Color(0xFFA8617F),
    glass: [Color(0xB8FFF0F6), Color(0x80FFDAE7)],
    glassLine: Color(0xE6FFF6FA),
    tile: Color(0x9EFFFAFC),
    tabsBg: Color(0x33BE4678),
    track: Color(0x33A33A6C),
    bar: Color(0xFFC9507F),
    nav: Color(0xC7FFE8F0),
    choice: Color(0x61A33A6C),
    sheet: [Color(0xFFFFF1F7), Color(0xFFFFE2ED)],
    sheetEdge: Color(0xFFFFF9FC),
    tint: Color(0x1FA33A6C),
    barrier: Color(0x6B5E1A3E),
    page: [Color(0xFFFBCFDE), Color(0xFFF5B0C8), Color(0xFFEC8FB2)],
    glow: [Color(0xF2FFF0F6), Color(0x61E66EA0), Color(0x6BFFB0A0)],
    petals: [Color(0xFFFFF3F7), Color(0x8CE88DB0), Color(0xFFFFE1EB), Color(0xFFFFF3F7)],
    pictureLabel: Color(0xE0FFEEF5),
  );

  static const blue = EnkhekhColors(
    ink: Color(0xFF123A5E),
    sub: Color(0xFF24496B),
    strong: Color(0xFF1F557F),
    fill: Color(0xFF25618F),
    field: Color(0xFF4F7FA6),
    glass: [Color(0xB8F2FAFF), Color(0x80DAEDFB)],
    glassLine: Color(0xE6F8FCFF),
    tile: Color(0x9EFAFDFF),
    tabsBg: Color(0x333278B4),
    track: Color(0x3325618F),
    bar: Color(0xFF4A90C6),
    nav: Color(0xC7E8F4FE),
    choice: Color(0x6125618F),
    sheet: [Color(0xFFF2FAFF), Color(0xFFDDEFFB)],
    sheetEdge: Color(0xFFFBFDFF),
    tint: Color(0x1F25618F),
    barrier: Color(0x6B123A5E),
    page: [Color(0xFFD2E8F9), Color(0xFFAED4F0), Color(0xFF86BBE3)],
    glow: [Color(0xF2F4FBFF), Color(0x5C5AA0DC), Color(0x6B96E1EB)],
    petals: [Color(0xFFF6FBFF), Color(0x8C6FB0E0), Color(0xFFE3F2FD), Color(0xFFF6FBFF)],
    pictureLabel: Color(0xE0ECF7FF),
  );

  factory EnkhekhColors.of(BabyTheme theme) => theme == BabyTheme.boy ? blue : pink;

  Gradient get glassGradient => CssGradient(150, glass);
  Gradient get sheetGradient => CssGradient(170, sheet);

  @override
  EnkhekhColors copyWith() => this;

  @override
  EnkhekhColors lerp(covariant EnkhekhColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> mixAll(List<Color> a, List<Color> b) => [for (var i = 0; i < a.length; i++) mix(a[i], b[i])];
    return EnkhekhColors(
      ink: mix(ink, other.ink),
      sub: mix(sub, other.sub),
      strong: mix(strong, other.strong),
      fill: mix(fill, other.fill),
      field: mix(field, other.field),
      glass: mixAll(glass, other.glass),
      glassLine: mix(glassLine, other.glassLine),
      tile: mix(tile, other.tile),
      tabsBg: mix(tabsBg, other.tabsBg),
      track: mix(track, other.track),
      bar: mix(bar, other.bar),
      nav: mix(nav, other.nav),
      choice: mix(choice, other.choice),
      sheet: mixAll(sheet, other.sheet),
      sheetEdge: mix(sheetEdge, other.sheetEdge),
      tint: mix(tint, other.tint),
      barrier: mix(barrier, other.barrier),
      page: mixAll(page, other.page),
      glow: mixAll(glow, other.glow),
      petals: mixAll(petals, other.petals),
      pictureLabel: mix(pictureLabel, other.pictureLabel),
    );
  }

  static final _dialogButton = TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: nunito(16, 24, 800));

  ThemeData material() {
    final solid = sheet.first;
    final solidTint = Color.alphaBlend(tint, solid);
    final scheme = ColorScheme.fromSeed(
      seedColor: fill,
      primary: fill,
      onPrimary: paper,
      secondary: strong,
      surface: solid,
      onSurface: ink,
      onSurfaceVariant: sub,
      surfaceContainerHigh: solid,
      surfaceContainerHighest: solidTint,
      primaryContainer: solidTint,
      onPrimaryContainer: strong,
      outline: field,
      outlineVariant: track,
      error: danger,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: page.first,
      fontFamily: 'Nunito',
      extensions: [this],
      datePickerTheme: DatePickerThemeData(
        subHeaderForegroundColor: ink,
        backgroundColor: solid,
        surfaceTintColor: Colors.transparent,
        headerForegroundColor: ink,
        headerHeadlineStyle: nunito(22, 30, 800),
        headerHelpStyle: nunito(15, 22, 700),
        weekdayStyle: nunito(14, 21, 700, sub),
        dayStyle: nunito(16, 22, 700),
        cancelButtonStyle: _dialogButton,
        confirmButtonStyle: _dialogButton,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: solid,
        helpTextStyle: nunito(15, 22, 700, sub),
        dialBackgroundColor: solidTint,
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

/// The opening animation and the login, always pink.
abstract final class OpeningColors {
  static const glow = [Color(0xF2FFE2EC), Color(0x8CFFD6E4), Color(0x00FFD6E4)];
  static const rose = Color(0x8CD65C8F);
  static const peach = Color(0x8CFFB0A0);
  static const petals = [Color(0xFFD65C8F), Color(0xFFFFE4ED), Color(0xFFFFE4ED)];
  static const arch = Color(0x8CFFE3EC);
  static const archLine = Color(0x8CFFF1F6);
  static const ring = Color(0xFFC9507F);
  static const ground = Color(0x8CDB7FA3);
  static const stem = Color(0xFF8FA06E);
  static const leaf = Color(0xFFA9B584);
  static const bud = Color(0xFFEE7F9C);
  static const number = Color(0xFF6A2145);
  static const card = [Color(0x9EFFE2EC), Color(0x66FFCDDE)];
  static const cardLine = Color(0xD9FFEBF2);
  static const cardShadow = Color(0x47962D5F);
  static const field = Color(0xB8FFF0F5);
}

/// A linear gradient at an angle, laid out the way CSS does it.
class CssGradient extends LinearGradient {
  const CssGradient(this.degrees, List<Color> colors) : super(colors: colors);
  final double degrees;

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final a = degrees * math.pi / 180;
    final dir = Offset(math.sin(a), -math.cos(a));
    final half = (rect.width * dir.dx.abs() + rect.height * dir.dy.abs()) / 2;
    return ui.Gradient.linear(rect.center - dir * half, rect.center + dir * half, colors);
  }
}

extension EnkhekhContext on BuildContext {
  EnkhekhColors get colors => Theme.of(this).extension<EnkhekhColors>() ?? EnkhekhColors.pink;
}

/// Text style from the design: size and line height in pixels, weight 500–800.
/// Without a color the text takes the theme's `ink`, or the color of the
/// button it stands on.
TextStyle nunito(double size, double line, int weight, [Color? color]) => TextStyle(
      fontFamily: 'Nunito',
      fontSize: size,
      height: line / size,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: FontWeight.values[weight ~/ 100 - 1],
      letterSpacing: 0,
      color: color,
    );
