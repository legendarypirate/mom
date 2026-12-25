import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/enkhekh_theme.dart';
import 'petals.dart';

/// Times of the opening, in seconds.
abstract final class Opening {
  /// Everything is in place.
  static const end = 5.1;

  /// Where a tap jumps to: her belly is full and the card comes up.
  static const skipTo = 3.6;

  /// How far her belly and the arch line are.
  static double grown(double t) => smooth(progress(t, 0.75, 3.25));

  /// How far the scene has moved up to make room for the card.
  static double lifted(double t) => smooth(progress(t, 3.65, 4.55));
}

/// 0 before [from], 1 after [to].
double progress(double t, double from, double to) => ((t - from) / (to - from)).clamp(0.0, 1.0);
double easeOut(double x) => 1 - math.pow(1 - x, 3).toDouble();
double smooth(double x) => x * x * (3 - 2 * x);
double mix(double a, double b, double k) => a + (b - a) * k;

/// Goes a little too far and comes back.
double popOut(double x) {
  if (x <= 0) return 0;
  if (x >= 1) return 1;
  final d = x - 1;
  return 1 + 2.4 * d * d * d + 1.4 * d * d;
}

Future<ui.Image> loadPicture(String asset) async {
  final codec = await ui.instantiateImageCodecFromBuffer(await rootBundle.loadBuffer(asset));
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

/// The pictures of the scene. The big sheet with the growing belly is only
/// kept while it is needed.
class ScenePictures {
  ScenePictures._(this._mother, this._sheet, this.full, this.heart);

  static Future<ScenePictures> load() async {
    final [mother, sheet, heart] = await Future.wait([
      for (final name in ['mother', 'belly', 'heart']) loadPicture('assets/anim/$name.webp'),
    ]);
    final recorder = ui.PictureRecorder();
    _drawFrame(Canvas(recorder), mother, sheet, _lastFrame, Paint());
    final picture = recorder.endRecording();
    final full = await picture.toImage(_width, _height);
    picture.dispose();
    return ScenePictures._(mother, sheet, full, heart);
  }

  static const _width = 585;
  static const _height = 915;
  static const _lastFrame = 39;

  ui.Image? _mother;
  ui.Image? _sheet;

  /// Her picture with the full belly.
  final ui.Image full;
  final ui.Image heart;

  void dropSheet() {
    _mother?.dispose();
    _sheet?.dispose();
    _mother = _sheet = null;
  }

  void dispose() {
    dropSheet();
    full.dispose();
    heart.dispose();
  }

  /// Draws her 390 wide, [grown] from 0 to 1.
  void draw(Canvas canvas, double grown, Paint paint) {
    canvas.save();
    canvas.scale(390 / _width);
    final mother = _mother;
    final sheet = _sheet;
    if (grown >= 1 || mother == null || sheet == null) {
      canvas.drawImage(full, Offset.zero, paint);
    } else {
      _drawFrame(canvas, mother, sheet, (_lastFrame * grown).round(), paint);
    }
    canvas.restore();
  }

  /// The belly frame replaces its part of the picture. Both clips meet exactly,
  /// one pixel inside the frame, so no line and no neighbor frame shows.
  static void _drawFrame(Canvas canvas, ui.Image mother, ui.Image sheet, int frame, Paint paint) {
    const area = Rect.fromLTWH(240, 420, 345, 495);
    const inside = Rect.fromLTRB(241, 421, 585, 915);
    canvas
      ..save()
      ..clipRect(inside, clipOp: ui.ClipOp.difference, doAntiAlias: false)
      ..drawImage(mother, Offset.zero, paint)
      ..restore()
      ..save()
      ..clipRect(inside, doAntiAlias: false)
      ..drawImageRect(sheet, Rect.fromLTWH(frame % 8 * 345, (frame ~/ 8) * 495, 345, 495), area, paint)
      ..restore();
  }
}

/// Lights and petals behind the login, as large as the screen.
class OpeningBackdropPainter extends CustomPainter {
  OpeningBackdropPainter(this.time, {required this.still}) : super(repaint: time);
  final ValueNotifier<double> time;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final live = still ? 0.0 : 1.0;
    final scale = math.max(size.width / 390, size.height / 844);
    final page = Offset.zero & size;
    canvas.clipRect(page);
    canvas.drawRect(
      page,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: EnkhekhColors.pink.page,
          stops: const [0, 0.45, 1],
        ).createShader(page),
    );

    void light(double x, double y, double radius, List<Color> colors, List<double>? stops) {
      final center = Offset(x / 390 * size.width, y / 844 * size.height);
      final circle = Rect.fromCircle(center: center, radius: radius * scale);
      canvas.drawCircle(center, radius * scale, Paint()..shader = RadialGradient(colors: colors, stops: stops).createShader(circle));
    }

    final shown = easeOut(progress(t, 0, 0.8));
    light(
      195,
      320,
      247 * (mix(0.6, 1, easeOut(progress(t, 0, 1))) + live * 0.03 * math.sin(t * 1.3)),
      [for (final c in OpeningColors.glow) c.withValues(alpha: c.a * shown)],
      const [0, 0.6, 1],
    );
    light(
      50 + live * 14 * math.sin(t * 0.5),
      730 + live * 10 * math.cos(t * 0.6),
      168,
      [OpeningColors.rose, OpeningColors.rose.withValues(alpha: 0)],
      null,
    );
    light(
      360 - live * 12 * math.sin(t * 0.45),
      640 + live * 12 * math.sin(t * 0.55),
      158,
      [OpeningColors.peach, OpeningColors.peach.withValues(alpha: 0)],
      null,
    );

    final length = size.height + 56;
    final petalsShown = progress(t, 0, 1.2);
    for (var i = 0; i < 14; i++) {
      final s = petalSeed(i, 73, 97);
      final r = petalSeed(i, 41, 89);
      drawPetal(
        canvas,
        at: Offset(
          r * size.width + live * 20 * math.sin(t * 0.6 + i * 2),
          (s * length + live * t * (16 + 16 * r)) % length - 28,
        ),
        turn: i + live * t * (0.25 + 0.4 * s),
        scaleX: 0.6 + 0.7 * s,
        scaleY: 0.6 + 0.7 * s,
        color: OpeningColors.petals[i % 3].withValues(alpha: petalsShown * (0.35 + 0.4 * r)),
      );
    }
  }

  @override
  bool shouldRepaint(OpeningBackdropPainter old) => old.still != still;
}

/// How the scene fits the screen. The design is 390 x 844.
class SceneLayout {
  SceneLayout(Size screen, double statusBar)
      : width = screen.width,
        top = statusBar > 0 ? statusBar - 16 : 0,
        opening = math.min(screen.width / 390, (screen.height - math.max(0, statusBar - 16)) / 844),
        rest = math.min(screen.width / 390, math.max(screen.height, 680) / 844);

  final double width;

  /// Everything moves down by this much to stay below the status bar.
  final double top;

  /// Scale while her belly grows, when nothing can be scrolled.
  final double opening;

  /// Scale beside the login card.
  final double rest;

  /// Left edge of the logo and the slogan, and the room up to her hair.
  double get left => math.max(24, width / 2 - 171 * rest);
  double get sloganWidth => width / 2 - 20 * rest - 8 - left;

  @override
  bool operator ==(Object other) =>
      other is SceneLayout && other.width == width && other.top == top && other.opening == opening && other.rest == rest;

  @override
  int get hashCode => Object.hash(width, top, opening, rest);
}

/// The mother with the arch, leaves and heart. Its height ends where the login
/// card starts; she is drawn on below that, behind the card.
class OpeningScenePainter extends CustomPainter {
  OpeningScenePainter(this.time, this.pictures, this.layout, {required this.still, required this.picturesAt})
      : super(repaint: time);
  final ValueNotifier<double> time;
  final ScenePictures? pictures;
  final SceneLayout layout;
  final bool still;

  /// When the pictures were loaded: she fades in if that was after the start.
  final double picturesAt;

  static final _arch = Path()
    ..moveTo(10, 610)
    ..lineTo(10, 145)
    ..arcToPoint(const Offset(400, 145), radius: const Radius.circular(195))
    ..lineTo(400, 610);
  static final _archLength = _arch.computeMetrics().first;
  static final _stems = [
    for (final path in [
      Path()
        ..moveTo(352, 590)
        ..cubicTo(392, 556, 414, 500, 426, 408),
      Path()
        ..moveTo(66, 430)
        ..cubicTo(32, 400, 8, 352, 0, 292),
    ])
      path.computeMetrics().first,
  ];
  static final _largeLeaf = _leaf([12, -20, 42, -22, 60, -4, 44, 14, 14, 16]);
  static final _smallLeaf = _leaf([10, -17, 32, -18, 46, -3, 34, 11, 12, 13]);
  static final _middleLeaf = _leaf([11, -18, 38, -20, 54, -4, 40, 12, 13, 14]);
  static Path _leaf(List<double> p) => Path()
    ..cubicTo(p[0], p[1], p[2], p[3], p[4], p[5])
    ..cubicTo(p[6], p[7], p[8], p[9], 0, 0)
    ..close();
  static final _bud = Path()
    ..moveTo(0, 8)
    ..cubicTo(-15, 0, -13, -18, -6, -22)
    ..cubicTo(-3, -18, 3, -18, 6, -22)
    ..cubicTo(13, -18, 15, 0, 0, 8)
    ..close();

  /// Place, angle and shape, in the order they open.
  static final _leaves = [
    (382.0, 556.0, 70.0, _largeLeaf),
    (396.0, 534.0, -118.0, _largeLeaf),
    (410.0, 500.0, -8.0, _smallLeaf),
    (420.0, 456.0, -138.0, _middleLeaf),
    (425.0, 414.0, -68.0, _middleLeaf),
    (44.0, 408.0, -172.0, _largeLeaf),
    (24.0, 374.0, -42.0, _smallLeaf),
    (8.0, 334.0, -160.0, _smallLeaf),
    (0.0, 286.0, 0.0, _bud),
  ];

  static Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  static Color _fade(Color color, double opacity) => color.withValues(alpha: color.a * opacity);

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final shown = easeOut(progress(t, 0, 0.7));
    if (shown == 0) return;
    final live = still ? 0.0 : 1.0;
    final grown = Opening.grown(t);
    final up = Opening.lifted(t);

    final fit = mix(layout.opening, layout.rest, up);
    final zoom = mix(0.8, 0.64, up);
    // On a long screen she goes lower, so that the card covers her feet.
    final gap = math.max(0.0, size.height + 30 - layout.top - layout.rest * (92 + 610 * 0.64));
    canvas
      ..save()
      ..translate(
        layout.width / 2 + fit * mix(0, 46, up),
        layout.top + fit * mix(136, 92, up) + gap * up,
      )
      ..scale(fit * zoom)
      ..translate(-195, 0);
    if (shown < 1) {
      canvas.saveLayer(const Rect.fromLTRB(-60, -80, 450, 640), Paint()..color = Color.fromRGBO(0, 0, 0, shown));
    }

    if (up < 1) {
      canvas
        ..drawPath(_arch, Paint()..color = _fade(OpeningColors.arch, 1 - up))
        ..drawPath(_arch, _line(_fade(OpeningColors.archLine, 1 - up), 5));
      if (grown > 0.004) {
        canvas.drawPath(
          _archLength.extractPath(0, _archLength.length * grown),
          _line(_fade(OpeningColors.ring, 1 - up), 7),
        );
      }
    }
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(200, 608), width: 470, height: 52),
      Paint()..color = OpeningColors.ground,
    );
    for (final (i, stem) in _stems.indexed) {
      final k = smooth(progress(t, 0.9 + i * 0.25, 2.2 + i * 0.25));
      if (k > 0.01) canvas.drawPath(stem.extractPath(0, stem.length * k), _line(OpeningColors.stem, 4));
    }
    for (final (i, (x, y, angle, shape)) in _leaves.indexed) {
      final k = popOut(progress(t, 1.25 + i * 0.15, 1.85 + i * 0.15));
      if (k <= 0) continue;
      canvas
        ..save()
        ..translate(x, y)
        ..rotate((angle + live * 3 * math.sin(t * 1.2 + i)) * math.pi / 180)
        ..scale(k)
        ..drawPath(shape, Paint()..color = shape == _bud ? OpeningColors.bud : OpeningColors.leaf)
        ..restore();
    }

    final pulse = progress(t, 3.15, 4.15);
    if (pulse > 0 && pulse < 1 && !still) {
      final k = mix(0.5, 1.7, easeOut(pulse));
      canvas.drawCircle(const Offset(300, 440), 107.5 * k, _line(_fade(EnkhekhColors.paper, 0.75 * (1 - pulse)), 5 * k));
    }

    final pictures = this.pictures;
    if (pictures != null) {
      final loaded = still ? 1.0 : progress(t, picturesAt, picturesAt + 0.25);
      final appear = progress(t, 0.1, 0.9);
      final breath = live * math.sin(t * 1.9);
      canvas
        ..save()
        ..translate(195, 610 + mix(26, 0, easeOut(appear)))
        ..scale(1 + 0.003 * breath, 1 + 0.005 * breath)
        ..translate(-195, -610);
      pictures.draw(canvas, grown, _picture(easeOut(progress(t, 0.1, 0.7)) * loaded));
      canvas.restore();

      final heart = popOut(progress(t, 3.1, 3.65));
      if (heart > 0) {
        final image = pictures.heart;
        canvas
          ..save()
          ..translate(332 + 44, 168 + 39 + live * 4 * math.sin(t * 1.6))
          ..scale(heart + live * _beat(t));
        canvas.drawImageRect(
          image,
          Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
          const Rect.fromLTRB(-44, -39, 44, 39),
          _picture(progress(t, 3.1, 3.2) * loaded),
        );
        canvas.restore();
      }
    }
    if (shown < 1) canvas.restore();
    canvas.restore();
  }

  static Paint _picture(double opacity) => Paint()
    ..filterQuality = FilterQuality.medium
    ..color = Color.fromRGBO(0, 0, 0, opacity);

  /// Two small beats every second and a half.
  static double _beat(double t) {
    if (t <= 3.7) return 0;
    final b = (t - 3.7) % 1.5;
    return 0.1 * math.exp(-b * 7) * math.sin(b * 16) + (b > 0.28 ? 0.07 * math.exp(-(b - 0.28) * 9) : 0);
  }

  @override
  bool shouldRepaint(OpeningScenePainter old) =>
      old.pictures != pictures || old.layout != layout || old.still != still || old.picturesAt != picturesAt;
}
