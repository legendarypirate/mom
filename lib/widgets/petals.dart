import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Falling petals behind a page. Only this layer is painted again on every
/// frame, no widget is rebuilt. It stops by itself when another page covers it
/// or the app goes to the background.
class Petals extends StatefulWidget {
  const Petals({super.key, required this.colors});
  final List<Color> colors;

  @override
  State<Petals> createState() => _PetalsState();
}

class _PetalsState extends State<Petals> with SingleTickerProviderStateMixin {
  static const _hour = Duration(hours: 1);
  late final _seconds = AnimationController(vsync: this, upperBound: _hour.inSeconds.toDouble(), duration: _hour);
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _seconds.stop();
    } else if (!_seconds.isAnimating) {
      _seconds.repeat();
    }
  }

  @override
  void dispose() {
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(painter: _PetalsPainter(_seconds, widget.colors, still: _still), size: Size.infinite),
        ),
      );
}

class _PetalsPainter extends CustomPainter {
  _PetalsPainter(this.seconds, this.colors, {required this.still}) : super(repaint: seconds);
  final Animation<double> seconds;
  final List<Color> colors;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final t = still ? 0.0 : seconds.value;
    final sway = still ? 0.0 : 22.0;
    final length = size.height + 60;
    for (var i = 0; i < (size.height / 62).round(); i++) {
      final s = petalSeed(i, 73, 97);
      final r = petalSeed(i, 41, 89);
      final scale = 0.75 + 0.75 * s;
      final color = colors[i % colors.length];
      drawPetal(
        canvas,
        at: Offset(r * size.width + sway * math.sin(t * 0.6 + i * 2), (s * length + t * (14 + 14 * r)) % length - 30),
        turn: i + t * (0.25 + 0.4 * s),
        scaleX: scale,
        scaleY: scale * (0.55 + 0.45 * math.cos(i + t * 0.7).abs()),
        color: color.withValues(alpha: color.a * (0.55 + 0.4 * r)),
      );
    }
  }

  @override
  bool shouldRepaint(_PetalsPainter old) => old.colors != colors || old.still != still;
}

/// A fixed number from 0 to 1 that looks random.
double petalSeed(int i, int step, int size) => i * step % size / size;

final _petal = Path()
  ..moveTo(0, 7)
  ..cubicTo(-9, 2, -7, -8, 0, -7)
  ..cubicTo(7, -8, 9, 2, 0, 7);

void drawPetal(
  Canvas canvas, {
  required Offset at,
  required double turn,
  required double scaleX,
  required double scaleY,
  required Color color,
}) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn)
    ..scale(scaleX, scaleY)
    ..drawPath(_petal, Paint()..color = color)
    ..restore();
}
