import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../widgets/common.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.state});
  final AppState state;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _phoneFocus = FocusNode();
  final _passFocus = FocusNode();
  String? _phoneError;
  String? _passError;
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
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
      return;
    }

    setState(() => _busy = true);
    final err = await guarded(() => widget.state.login(phone, password));
    if (!mounted) return;
    setState(() {
      _passError = err;
      _busy = false;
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
            Text('Бүртгэл болон шинэ нууц үгийг харьяа хорооны эмч тань өгнө.', style: nunito(17, 26, 600, EnkhekhColors.body)),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Ойлголоо', fontSize: 18, onPressed: () => Navigator.pop(ctx)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: EnkhekhColors.paper,
        body: SingleChildScrollView(
          child: Column(
            children: [
              const _HeroHeader(),
              // The white form overlaps the picture by 28 px.
              Transform.translate(
                offset: const Offset(0, -28),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(24, 28, 24, MediaQuery.viewPaddingOf(context).bottom),
                  decoration: const BoxDecoration(
                    color: EnkhekhColors.paper,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: AutofillGroup(child: _form()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text('Тавтай морил, ээж ээ', style: nunito(24, 32, 800))),
        const SizedBox(height: 16),
        EnkField(
          label: 'Утасны дугаар',
          controller: _phone,
          focusNode: _phoneFocus,
          hint: '8 оронтой дугаар',
          error: _phoneError,
          height: 58,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          inputFormatters: [DigitFormatter()],
          autofillHints: const [AutofillHints.telephoneNumberNational],
          onChanged: (_) {
            if (_phoneError != null) setState(() => _phoneError = null);
          },
          onSubmitted: (_) => _passFocus.requestFocus(),
        ),
        const SizedBox(height: 16),
        EnkField(
          label: 'Нууц үг',
          controller: _pass,
          focusNode: _passFocus,
          hint: 'Эмчээс авсан нууц үг',
          error: _passError,
          height: 58,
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
              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 24, color: EnkhekhColors.sub),
            ),
          ),
        ),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Нэвтрэх', busy: _busy, height: 58, fontSize: 18, onPressed: _submit),
        const SizedBox(height: 18),
        LinkButton(label: 'Нэвтэрч чадахгүй байна уу?', onPressed: _openHelp),
      ],
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader();

  @override
  Widget build(BuildContext context) {
    // On a phone the logo moves below the status bar and the picture follows.
    final top = MediaQuery.viewPaddingOf(context).top;
    final shift = top > 0 ? top - 16 : 0.0;
    return Container(
      height: 384 + shift,
      color: EnkhekhColors.loginBg,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            right: -26,
            top: 62 + shift,
            width: 300,
            height: 332,
            child: ExcludeSemantics(
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => const RadialGradient(
                  center: Alignment(0.04, 0.08),
                  radius: 0.52,
                  colors: [Colors.white, Colors.white, Colors.transparent],
                  stops: [0, 0.62, 1],
                  transform: _StretchDown(199.2 / 156, 0.54),
                ).createShader(rect),
                child: Image.asset('assets/login_hero.webp', fit: BoxFit.cover),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            top: 28 + shift,
            child: Row(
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
          Positioned(left: 24, top: 168 + shift, child: Text('Хамтдаа,\nалхам\nбүрд.', style: nunito(28, 35, 800))),
        ],
      ),
    );
  }
}

/// Makes the round gradient an ellipse: stretches it vertically around
/// [center], a fraction of the height.
class _StretchDown extends GradientTransform {
  const _StretchDown(this.scale, this.center);
  final double scale;
  final double center;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final y = bounds.top + bounds.height * center;
    return Matrix4.identity()
      ..setEntry(1, 1, scale)
      ..setEntry(1, 3, y - y * scale);
  }
}
