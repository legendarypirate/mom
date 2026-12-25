import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../theme/enkhekh_theme.dart';
import 'opening_scene.dart';

/// Lies over the baby's picture: the baby grows from week 3 to week 40, and then the
/// picture of the mother's own week is back. Starts by itself once each time
/// the app is started; a tap stops it or plays it again.
class BabyGrowth extends StatefulWidget {
  const BabyGrowth({super.key, required this.active, required this.child});

  /// Хяналт is open and shows the mother's own week.
  final bool active;
  final Widget child;

  /// It has already started by itself since the app was started.
  @visibleForTesting
  static bool played = false;

  @override
  State<BabyGrowth> createState() => _BabyGrowthState();
}

class _BabyGrowthState extends State<BabyGrowth> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _speed = 1.35;

  late final Ticker _ticker = createTicker((elapsed) {
    final t = elapsed.inMicroseconds / Duration.microsecondsPerSecond * _speed;
    if (t >= _Growth.end) {
      _stop();
    } else {
      _time.value = t;
    }
  });
  final _time = ValueNotifier(0.0);
  Timer? _wait;
  ui.Image? _sheet;

  /// Counts the starts and stops, so that a late picture starts nothing.
  int _turn = 0;
  bool _running = false;
  bool _inFront = true;
  bool _still = false;

  bool get _allowed => widget.active && _inFront;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    // A pop-up or another page lies on top.
    _inFront = ModalRoute.isCurrentOf(context) ?? true;
    _check();
  }

  @override
  void didUpdateWidget(BabyGrowth old) {
    super.didUpdateWidget(old);
    _check();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _stop();
    } else {
      _check();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _wait?.cancel();
    _ticker.dispose();
    _time.dispose();
    _sheet?.dispose();
    super.dispose();
  }

  void _check() {
    if (!_allowed) {
      _stop();
    } else if (!BabyGrowth.played && !_running && !_still) {
      _running = true;
      _wait = Timer(const Duration(milliseconds: 250), () => _play(byItself: true));
    }
  }

  Future<void> _play({bool byItself = false}) async {
    _running = true;
    final turn = ++_turn;
    final ui.Image sheet;
    try {
      sheet = await loadPicture('assets/anim/baby_growth.webp');
    } catch (_) {
      // Her picture simply stays.
      if (byItself) BabyGrowth.played = true;
      if (turn == _turn) _running = false;
      return;
    }
    if (!mounted || turn != _turn) return sheet.dispose();
    if (byItself) BabyGrowth.played = true;
    _time.value = 0;
    setState(() => _sheet = sheet);
    _ticker.start();
  }

  void _stop() {
    if (!_running) return;
    _running = false;
    _turn++;
    _wait?.cancel();
    _ticker.stop();
    final sheet = _sheet;
    if (sheet == null) return;
    _sheet = null;
    sheet.dispose();
    // This can happen while the page is being built.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final sheet = _sheet;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (sheet != null)
          ExcludeSemantics(
            child: RepaintBoundary(
              child: ValueListenableBuilder(
                valueListenable: _time,
                builder: (context, t, _) => _Overlay(sheet: sheet, growth: _Growth(t)),
              ),
            ),
          ),
        if (widget.active)
          Semantics(
            container: true,
            button: true,
            label: 'Хүүхдийн өсөлтийг үзэх',
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _running ? _stop() : _play()),
          ),
      ],
    );
  }
}

/// Everything that is shown at one moment.
class _Growth {
  const _Growth(this.t);
  final double t;

  /// The weeks of the nine pictures.
  static const _weeks = [3, 4, 6, 9, 13, 18, 23, 28, 35];
  static const _last = 8;
  static const _goal = 40;
  static const end = _last + 4.2;

  int get _step => math.min(_last, t.floor());
  double get _change => _step < _last ? progress(t, _step + 0.4, _step + 1) : 0;

  int get frame => _change >= 1 ? (_step + 1) * 9 : _step * 9 + math.min(8, (_change * 9).round());
  double get zoom => 1.045 + 0.035 * math.sin(t * 1.1);
  double get week => _step < _last
      ? mix(_weeks[_step].toDouble(), _weeks[_step + 1].toDouble(), smooth(_change))
      : mix(_weeks[_last].toDouble(), _goal.toDouble(), smooth(progress(t, _last.toDouble(), _last + 1)));
  double get opacity => math.min(progress(t, 0, 0.35), 1 - progress(t, end - 0.8, end));

  /// The greeting at the end, and its beating heart.
  double get greeting => progress(t, _last + 1, _last + 1.5);
  double get heart => popOut(greeting) + (greeting >= 1 ? 0.12 * math.sin((t - _last) * 7) : 0);

  double get part => week / _goal;
}

class _Overlay extends StatelessWidget {
  const _Overlay({required this.sheet, required this.growth});
  final ui.Image sheet;
  final _Growth growth;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final g = growth;
    Widget label({required EdgeInsets padding, required double height, required Widget child}) => Container(
          constraints: BoxConstraints(minHeight: height),
          padding: padding,
          decoration: ShapeDecoration(color: c.pictureLabel, shape: const StadiumBorder()),
          child: child,
        );
    return Opacity(
      opacity: g.opacity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _FramePainter(sheet, g.frame, g.zoom)),
          Positioned(
            left: 12,
            top: 12,
            child: label(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              child: Text(
                '${g.week.round()}-р долоо хоног',
                style: nunito(16, 24, 800, c.ink).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
          ),
          if (g.greeting > 0)
            Positioned(
              left: 12,
              right: 12,
              bottom: 16,
              child: Align(
                alignment: Alignment.bottomLeft,
                heightFactor: 1,
                child: Opacity(
                  opacity: g.greeting,
                  child: Transform.translate(
                    offset: Offset(0, 14 * (1 - g.greeting)),
                    child: label(
                      height: 48,
                      padding: const EdgeInsets.fromLTRB(12, 8, 18, 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.scale(
                            scale: g.heart,
                            child: Image.asset('assets/anim/heart.webp', width: 36, height: 32),
                          ),
                          const SizedBox(width: 8),
                          Flexible(child: Text('Удахгүй уулзъя!', style: nunito(18, 26, 800, c.ink))),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 6,
            child: ColoredBox(
              color: EnkhekhColors.light,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: g.part,
                child: ColoredBox(color: c.fill),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.sheet, this.frame, this.zoom);
  final ui.Image sheet;
  final int frame;
  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    const picture = Size(410, 308);
    final corner = Offset(frame % 9 * picture.width, (frame ~/ 9) * picture.height);
    canvas.drawImageRect(
      sheet,
      Rect.fromCenter(
        center: corner + picture.center(Offset.zero),
        width: picture.width / zoom,
        height: picture.height / zoom,
      ),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.sheet != sheet || old.frame != frame || old.zoom != zoom;
}
