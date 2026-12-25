import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../widgets/common.dart';
import '../widgets/opening_scene.dart';

/// Saved when the opening animation has been shown once on this phone.
const introSeenKey = 'ehchuud_intro_seen_v1';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.state});
  final AppState state;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _phoneFocus = FocusNode();
  final _passFocus = FocusNode();
  String? _phoneError;
  String? _passError;
  bool _busy = false;
  bool _obscure = true;

  final _phoneKey = GlobalKey();
  final _passKey = GlobalKey();

  /// Seconds since the start of the opening. Runs on after it, for her breath,
  /// the heart, the petals and the card.
  final _time = ValueNotifier(0.0);

  /// The same, but it stops at the end of the opening.
  final _intro = ValueNotifier(0.0);

  /// How far the card floats, and how much of that is allowed: 0 while she types.
  final _lift = ValueNotifier(0.0);
  double _float = 1;

  late final Ticker _ticker = createTicker(_tick);
  double _startedAt = 0;
  ScenePictures? _pictures;
  double _picturesAt = 0;
  bool _still = false;
  bool _started = false;

  /// The card is in place and can be used.
  bool _open = false;
  bool _keyboard = false;

  @override
  void initState() {
    super.initState();
    _begin();
  }

  Future<void> _begin() async {
    final loading = _loadPictures();
    bool seen;
    try {
      seen = (await SharedPreferences.getInstance()).getBool(introSeenKey) ?? false;
    } catch (_) {
      seen = true;
    }
    if (!mounted) return;
    if (seen || _still) return _start(Opening.end);

    // The animation needs its pictures. Without them the login just opens.
    final patience = Timer(const Duration(seconds: 3), () => _start(Opening.end));
    _patience = patience;
    final loaded = await loading;
    patience.cancel();
    if (mounted) _start(loaded ? 0 : Opening.end);
  }

  Timer? _patience;

  Future<bool> _loadPictures() async {
    try {
      final pictures = await ScenePictures.load();
      if (!mounted) {
        pictures.dispose();
        return false;
      }
      if (_open) pictures.dropSheet();
      setState(() {
        _pictures = pictures;
        _picturesAt = _time.value;
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  void _start(double from) {
    if (_started) return;
    _started = true;
    _startedAt = from;
    _setTime(from);
    if (!_still) _ticker.start();
  }

  void _tick(Duration elapsed) => _setTime(_startedAt + elapsed.inMicroseconds / Duration.microsecondsPerSecond);

  void _setTime(double t) {
    final passed = t - _time.value;
    _time.value = t;
    _intro.value = math.min(t, Opening.end);
    if (t < Opening.end) return;
    if (!_open) _finish();
    final rest = _busy || _keyboard || _phoneFocus.hasFocus || _passFocus.hasFocus;
    _float += ((rest ? 0 : 1) - _float) * (1 - math.pow(0.92, passed * 60));
    if (_float < 0.001) _float = 0;
    _lift.value = 3 * math.sin((t - Opening.end) * 1.1) * _float;
  }

  void _finish() {
    setState(() => _open = true);
    _pictures?.dropSheet();
    _rememberIntro();
  }

  void _skip() {
    if (!_started || _time.value >= Opening.skipTo) return;
    _startedAt += Opening.skipTo - _time.value;
    _rememberIntro();
  }

  Future<void> _rememberIntro() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(introSeenKey, true);
    } catch (_) {
      // It plays once more next time.
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final still = MediaQuery.disableAnimationsOf(context);
    if (still == _still) return;
    _still = still;
    if (!_started) return;
    if (still) {
      _ticker.stop();
      // Not from here: the end of the opening rebuilds the page.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) _setTime(Opening.end);
      });
    } else {
      _startedAt = _time.value;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _patience?.cancel();
    _ticker.dispose();
    _time.dispose();
    _intro.dispose();
    _lift.dispose();
    _pictures?.dispose();
    _phone.dispose();
    _pass.dispose();
    _phoneFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final phone = _phone.text.replaceAll(RegExp(r'\D'), '');
    final password = _pass.text.trim();
    final phoneOk = RegExp(r'^\d{8}$').hasMatch(phone);
    final passOk = password.isNotEmpty;
    setState(() {
      _phoneError = phoneOk ? null : '8 оронтой утасны дугаараа зөв оруулна уу.';
      _passError = passOk ? null : 'Эмчээс авсан нууц үгээ оруулна уу.';
    });
    if (!phoneOk || !passOk) {
      (phoneOk ? _passFocus : _phoneFocus).requestFocus();
      _showField(phoneOk ? _passKey : _phoneKey);
      return;
    }

    setState(() => _busy = true);
    final err = await guarded(() => widget.state.login(phone, password));
    if (!mounted) return;
    setState(() {
      _passError = err;
      _busy = false;
    });
    if (err != null) _showField(_passKey);
  }

  /// Scrolls until the field and the error under it can be seen.
  void _showField(GlobalKey field) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = field.currentContext;
      if (target == null) return;
      for (final policy in [ScrollPositionAlignmentPolicy.keepVisibleAtEnd, ScrollPositionAlignmentPolicy.keepVisibleAtStart]) {
        Scrollable.ensureVisible(target, alignmentPolicy: policy);
      }
    });
  }

  void _openHelp() {
    showEnkhekhSheet<void>(
      context: context,
      title: 'Хорооны эмчдээ хандаарай',
      closeButton: false,
      child: Builder(
        builder: (ctx) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 6),
            Text('Бүртгэл болон шинэ нууц үгийг харьяа хорооны эмч тань өгнө.', style: nunito(17, 26, 600)),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Ойлголоо', fontSize: 18, onPressed: () => Navigator.pop(ctx)),
          ],
        ),
      ),
    );
  }

  /// Always pink, also on the phone of a mother with the blue theme.
  static final _pink = EnkhekhColors.pink.material();

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _pink,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: CustomPaint(painter: OpeningBackdropPainter(_time, still: _still))),
            Scaffold(
              backgroundColor: Colors.transparent,
              body: IgnorePointer(
                ignoring: !_open,
                child: ExcludeFocus(
                  excluding: !_open,
                  child: ExcludeSemantics(excluding: !_open, child: _page(context)),
                ),
              ),
            ),
            if (!_open) GestureDetector(behavior: HitTestBehavior.opaque, excludeFromSemantics: true, onTap: _skip),
          ],
        ),
      ),
    );
  }

  Widget _page(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final safe = MediaQuery.viewPaddingOf(context);
    final layout = SceneLayout(screen, safe.top);
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: screen.width, minHeight: screen.height),
        child: IntrinsicHeight(
          child: Column(
            children: [
              Expanded(child: SizedBox(width: screen.width, child: _scene(layout))),
              ValueListenableBuilder(
                valueListenable: _intro,
                builder: (context, t, child) => FractionalTranslation(
                  translation: Offset(0, mix(1.17, 0, popOut(progress(t, 3.85, 4.75)))),
                  child: child,
                ),
                child: ValueListenableBuilder(
                  valueListenable: _lift,
                  builder: (context, lift, child) => Transform.translate(offset: Offset(0, lift), child: child),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, math.max(20, safe.bottom + 8)),
                    child: _GlassCard(child: AutofillGroup(child: _form())),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The mother with the logo and the slogan. She reaches down behind the card.
  Widget _scene(SceneLayout layout) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: OpeningScenePainter(_time, _pictures, layout, still: _still, picturesAt: _picturesAt),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: layout.top + 656 * layout.opening,
          child: ExcludeSemantics(
            child: ValueListenableBuilder(valueListenable: _intro, builder: (_, t, _) => _WeekCount(t, scale: layout.opening)),
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: layout.left, top: layout.top + 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FadeIn(
                time: _intro,
                from: 0.2,
                offset: const Offset(0, -14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset('assets/login_logo.webp', width: 48, height: 48, fit: BoxFit.cover, excludeFromSemantics: true),
                    ),
                    const SizedBox(width: 12),
                    Text('Эхчүүд', style: nunito(22, 28, 800)),
                  ],
                ),
              ),
              SizedBox(height: 68 * layout.rest),
              // It ends before her hair and above the flower, also with large text.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: layout.sloganWidth, maxHeight: 108 * layout.rest),
                child: _FadeIn(
                  time: _intro,
                  from: 4.05,
                  offset: const Offset(-18, 0),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topLeft,
                    child: Text('Хамтдаа,\nалхам\nбүрд.', style: nunito(28, 35, 800)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  Widget _form() {
    // One after the other, while the card comes up.
    Widget item(int i, Widget child) =>
        _FadeIn(time: _intro, from: 4.2 + i * 0.09, seconds: 0.45, offset: const Offset(0, 16), child: child);
    const keepVisible = EdgeInsets.fromLTRB(20, 60, 20, 100);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        item(0, Semantics(header: true, child: Text('Тавтай морил, ээж ээ', style: nunito(24, 32, 800)))),
        const SizedBox(height: 12),
        item(
          1,
          EnkField(
            key: _phoneKey,
            label: 'Утасны дугаар',
            controller: _phone,
            focusNode: _phoneFocus,
            hint: '8 оронтой дугаар',
            error: _phoneError,
            radius: 18,
            fillColor: OpeningColors.field,
            scrollPadding: keepVisible,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            inputFormatters: [DigitFormatter()],
            autofillHints: const [AutofillHints.telephoneNumberNational],
            onChanged: (_) {
              if (_phoneError != null) setState(() => _phoneError = null);
            },
            onSubmitted: (_) => _passFocus.requestFocus(),
          ),
        ),
        const SizedBox(height: 12),
        item(
          2,
          EnkField(
            key: _passKey,
            label: 'Нууц үг',
            controller: _pass,
            focusNode: _passFocus,
            hint: 'Эмчээс авсан нууц үг',
            error: _passError,
            radius: 18,
            fillColor: OpeningColors.field,
            scrollPadding: keepVisible,
            obscure: _obscure,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onChanged: (_) {
              if (_passError != null) setState(() => _passError = null);
            },
            onSubmitted: (_) => _submit(),
            suffix: Padding(
              padding: const EdgeInsets.only(right: 5),
              child: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                tooltip: _obscure ? 'Нууц үг харах' : 'Нууц үг нуух',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 24, color: context.colors.sub),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        item(3, PrimaryButton(label: 'Нэвтрэх', busy: _busy, height: 58, radius: 18, fontSize: 18, onPressed: _submit)),
        const SizedBox(height: 12),
        item(4, LinkButton(label: 'Нэвтэрч чадахгүй байна уу?', color: OpeningColors.number, onPressed: _openHelp)),
      ],
    );
  }
}

/// Fades in and moves to its place, from the second [from] on.
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.time, required this.from, required this.offset, required this.child, this.seconds = 0.6});
  final ValueNotifier<double> time;
  final double from;
  final double seconds;
  final Offset offset;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: time,
        builder: (context, t, child) {
          final k = easeOut(progress(t, from, from + seconds));
          return Opacity(opacity: k, child: Transform.translate(offset: offset * (1 - k), child: child));
        },
        child: child,
      );
}

/// Counts the weeks while her belly grows. Drawn like a picture: its size
/// follows the screen and not the text size.
class _WeekCount extends StatelessWidget {
  const _WeekCount(this.time, {required this.scale});
  final double time;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final shown = easeOut(progress(time, 0.5, 1));
    final opacity = shown * (1 - smooth(progress(time, 3.55, 3.9)));
    if (opacity == 0) return const SizedBox.shrink();
    final style = nunito(80, 84, 800, OpeningColors.number);
    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, scale * (mix(20, 0, shown) - 24 * smooth(progress(time, 3.55, 3.95)))),
        child: Column(
          children: [
            Text(
              '${mix(4, 40, Opening.grown(time)).round()}',
              textScaler: TextScaler.noScaling,
              style: style.copyWith(
                fontSize: 80 * scale,
                letterSpacing: -2 * scale,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text('долоо хоног', textScaler: TextScaler.noScaling, style: nunito(20 * scale, 28 * scale, 800, OpeningColors.number)),
          ],
        ),
      ),
    );
  }
}

/// The only real blur in the app.
class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});
  final Widget child;

  static const _radius = BorderRadius.all(Radius.circular(32));

  /// Blurred, and the colors a quarter stronger, so that the glass stays pink.
  static final _blur = ui.ImageFilter.compose(
    outer: const ColorFilter.matrix([
      1.197, -0.179, -0.018, 0, 0, //
      -0.053, 1.071, -0.018, 0, 0, //
      -0.053, -0.179, 1.232, 0, 0, //
      0, 0, 0, 1, 0,
    ]),
    inner: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
  );

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: CustomPaint(
        painter: const _CardShadow(),
        child: ClipRRect(
          borderRadius: _radius,
          child: BackdropFilter(
            filter: _blur,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              decoration: BoxDecoration(
                gradient: const CssGradient(160, OpeningColors.card),
                borderRadius: _radius,
                border: Border.all(color: OpeningColors.cardLine, width: 1.5),
              ),
              child: Material(type: MaterialType.transparency, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// A shadow around the card only: under the glass it would show through.
class _CardShadow extends CustomPainter {
  const _CardShadow();

  @override
  void paint(Canvas canvas, Size size) {
    final card = _GlassCard._radius.toRRect(Offset.zero & size);
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect((Offset.zero & size).inflate(100))
          ..addRRect(card),
      )
      ..drawRRect(
        card.shift(const Offset(0, 24)),
        Paint()
          ..color = OpeningColors.cardShadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_CardShadow old) => false;
}
