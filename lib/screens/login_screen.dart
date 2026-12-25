import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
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
  void initState() {
    super.initState();
    _phoneFocus.addListener(() => setState(() {}));
    _passFocus.addListener(() => setState(() {}));
  }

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
    final err = await widget.state.login(phone, password);
    if (!mounted) return;
    setState(() {
      _passError = err;
      _busy = false;
    });
  }

  void _openHelp() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _HelpSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final compact = keyboard > 80;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: Column(
          children: [
            _HeroHeader(topInset: top, compact: compact, onHelp: _openHelp),
            Expanded(
              child: Transform.translate(
                offset: Offset(0, compact ? 0 : -24),
                child: Material(
                  color: Colors.white,
                  borderRadius: compact ? BorderRadius.zero : const BorderRadius.vertical(top: Radius.circular(27)),
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    child: _AuthCard(
                      bottomInset: compact ? 12 : bottom,
                      phone: _phone,
                      pass: _pass,
                      phoneFocus: _phoneFocus,
                      passFocus: _passFocus,
                      phoneError: _phoneError,
                      passError: _passError,
                      obscure: _obscure,
                      busy: _busy,
                      onToggleObscure: () => setState(() => _obscure = !_obscure),
                      onPhoneChanged: () {
                        if (_phoneError != null) setState(() => _phoneError = null);
                      },
                      onPassChanged: () {
                        if (_passError != null) setState(() => _passError = null);
                      },
                      onForgot: _openHelp,
                      onSubmit: _submit,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.topInset, required this.onHelp, this.compact = false});
  final double topInset;
  final VoidCallback onHelp;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: (compact ? 86 : 266) + topInset,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFDF0E9), Color(0xFFFAEDF4), Color(0xFFFFF1F5)],
            stops: [0.04, 0.65, 1],
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (!compact) ...[
              Positioned(
                right: -207,
                top: 48 + topInset * 0.2,
                child: _Ring(size: 340, color: const Color(0x29BA7293)),
              ),
              Positioned(
                right: -151,
                top: 100 + topInset * 0.2,
                child: _Ring(size: 250, color: const Color(0x29BA7293)),
              ),
            ],
            if (!compact)
              Positioned(
                right: -24,
                top: 49 + topInset * 0.35,
                width: 233,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const RadialGradient(
                    center: Alignment(0, 0.04),
                    radius: 0.82,
                    colors: [Colors.white, Colors.transparent],
                    stops: [0.52, 1],
                  ).createShader(rect),
                  child: Image.asset('assets/login_hero.webp', fit: BoxFit.contain),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(24, topInset + 19, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.asset('assets/login_logo.webp', width: 43, height: 43, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ЭНХЭХ',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.32,
                                color: Color(0xFF29283F),
                              ),
                            ),
                            Text(
                              'ЭХИЙН ЦАХИМ ДЭВТЭР',
                              style: TextStyle(
                                fontSize: 7.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                                color: Color(0xFF9E7483),
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: onHelp,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xB3FFFFFF),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0x24BE7A9A)),
                          ),
                          child: const Icon(Icons.help_outline_rounded, size: 19, color: Color(0xFF9E6781)),
                        ),
                      ),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 42),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xB8FFF9F8),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(color: Color(0xFFBE7191), shape: BoxShape.circle),
                            child: SizedBox(width: 6, height: 6),
                          ),
                          SizedBox(width: 7),
                          Text(
                            'ХАЙР ДҮҮРЭН АЯЛАЛ',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.35,
                              color: Color(0xFFA66B86),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Хамтдаа,\nалхам бүрд.',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        height: 1.17,
                        letterSpacing: -1.5,
                        color: Color(0xFF29283F),
                      ),
                    ),
                    const SizedBox(height: 7),
                    const SizedBox(
                      width: 183,
                      child: Text(
                        'Таны болон бяцхан үрийн тань эрүүл мэндийн хяналт нэг дор.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.53,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF847884),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color),
        ),
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.bottomInset,
    required this.phone,
    required this.pass,
    required this.phoneFocus,
    required this.passFocus,
    required this.phoneError,
    required this.passError,
    required this.obscure,
    required this.busy,
    required this.onToggleObscure,
    required this.onPhoneChanged,
    required this.onPassChanged,
    required this.onForgot,
    required this.onSubmit,
  });

  final double bottomInset;
  final TextEditingController phone;
  final TextEditingController pass;
  final FocusNode phoneFocus;
  final FocusNode passFocus;
  final String? phoneError;
  final String? passError;
  final bool obscure;
  final bool busy;
  final VoidCallback onToggleObscure;
  final VoidCallback onPhoneChanged;
  final VoidCallback onPassChanged;
  final VoidCallback onForgot;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(25, 24, 25, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(27)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'САЙН БАЙНА УУ?',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.7,
              color: Color(0xFFB76D8B),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                  letterSpacing: -1.5,
                  color: Color(0xFF29283F),
                ),
                children: const [
                  TextSpan(text: 'Тавтай морил, ээж ээ '),
                  TextSpan(text: '♡', style: TextStyle(color: Color(0xFFC57B97))),
                ],
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 11),
          const Text(
            'Харьяа хорооны эмчээсээ авсан утасны дугаар, нууц үгээр нэвтэрнэ үү.',
            style: TextStyle(fontSize: 12, height: 1.65, fontWeight: FontWeight.w500, color: Color(0xFF8D8994)),
          ),
          const SizedBox(height: 22),
          const _FieldLabel('Утасны дугаар'),
          _LoginField(
            focused: phoneFocus.hasFocus,
            invalid: phoneError != null,
            child: Row(
              children: [
                const Icon(Icons.smartphone_outlined, size: 20, color: Color(0xFFA5A0A9)),
                const SizedBox(width: 11),
                const Text(
                  '+976',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF504C5B)),
                ),
                Container(
                  width: 1,
                  height: 18,
                  margin: const EdgeInsets.symmetric(horizontal: 11),
                  color: const Color(0xFFE5E0E7),
                ),
                Expanded(
                  child: TextField(
                    controller: phone,
                    focusNode: phoneFocus,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [DigitFormatter()],
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF29283F), letterSpacing: 0.24),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: '8 оронтой дугаар',
                      hintStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFB3AEB8), letterSpacing: 0),
                    ),
                    onChanged: (_) => onPhoneChanged(),
                    onSubmitted: (_) => passFocus.requestFocus(),
                  ),
                ),
              ],
            ),
          ),
          _FieldError(phoneError),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: _FieldLabel('Нууц үг', bottom: 0)),
              TextButton(
                onPressed: onForgot,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB46B88),
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
                child: const Text('Мартсан уу?'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _LoginField(
            focused: passFocus.hasFocus,
            invalid: passError != null,
            child: Row(
              children: [
                const Icon(Icons.lock_outline_rounded, size: 20, color: Color(0xFFA5A0A9)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: pass,
                    focusNode: passFocus,
                    obscureText: obscure,
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF29283F)),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Эмчээс олгосон нууц үг',
                      hintStyle: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFFB3AEB8)),
                    ),
                    onChanged: (_) => onPassChanged(),
                    onSubmitted: (_) => onSubmit(),
                  ),
                ),
                IconButton(
                  onPressed: onToggleObscure,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 20,
                    color: const Color(0xFF87818F),
                  ),
                ),
              ],
            ),
          ),
          _FieldError(passError),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  begin: Alignment(-0.9, 0),
                  end: Alignment(1, 0),
                  colors: [Color(0xFFB85E83), Color(0xFFD781A0)],
                ),
                boxShadow: const [BoxShadow(color: Color(0x2BBB5B8A), blurRadius: 18, offset: Offset(0, 8))],
              ),
              child: ElevatedButton(
                onPressed: busy ? null : onSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white70,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                child: busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Нэвтрэх'),
                          SizedBox(width: 11),
                          Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5F7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.verified_user_outlined, size: 18, color: Color(0xFFAC6784)),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 11, height: 1.7, fontWeight: FontWeight.w600, color: Color(0xFF83727F)),
                      children: [
                        TextSpan(text: 'Бүртгэлийг хорооны эмч үүсгэнэ.\n', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF6F5668))),
                        TextSpan(text: 'Нэвтрэх эрхгүй эсвэл нууц үгээ мартсан бол эмчтэйгээ холбогдоорой.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          const Center(
            child: Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFFA6A0A9)),
                children: [
                  TextSpan(text: 'ЭНХЭХ '),
                  TextSpan(text: '♥', style: TextStyle(color: Color(0xFFB9869D))),
                  TextSpan(text: ' Эхийн цахим дэвтэр'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {this.bottom = 8});
  final String text;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF514B60))),
    );
  }
}

class _LoginField extends StatelessWidget {
  const _LoginField({required this.child, required this.focused, required this.invalid});
  final Widget child;
  final bool focused;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 56,
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: invalid
            ? const Color(0xFFFFF8F9)
            : focused
                ? Colors.white
                : const Color(0xFFFAF8FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: invalid
              ? const Color(0xFFCF5277)
              : focused
                  ? const Color(0xFFB96D90)
                  : const Color(0xFFE8E5E9),
        ),
        boxShadow: focused && !invalid ? const [BoxShadow(color: Color(0xFFFBEAF0), blurRadius: 0, spreadRadius: 4)] : null,
      ),
      child: child,
    );
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError(this.message);
  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Text(message!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, height: 1.5, color: Color(0xFFB94367))),
    );
  }
}

class _HelpSheet extends StatelessWidget {
  const _HelpSheet();

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 26, 24, 26 + bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(27)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: const Color(0xFFFFF0F3), borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.help_outline_rounded, color: Color(0xFFAA6483)),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF7F5F7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size(40, 40),
                ),
                icon: const Icon(Icons.close, size: 20, color: Color(0xFF6D6270)),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Нэвтрэхэд тусламж хэрэгтэй юу?',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, height: 1.3, letterSpacing: -0.9, color: Color(0xFF29283F)),
          ),
          const SizedBox(height: 8),
          const Text(
            'ЭНХЭХ-д бүртгүүлэх болон нууц үг сэргээхийг харьяа хорооны эмчээрээ дамжуулан хийнэ.',
            style: TextStyle(fontSize: 13, height: 1.8, color: Color(0xFF817B85)),
          ),
          const SizedBox(height: 8),
          const _HelpStep(n: '1', text: 'Харьяа хорооны өрхийн эрүүл мэндийн төвийн эмчдээ хандана.'),
          const _HelpStep(n: '2', text: 'Бүртгэлтэй утасны дугаар, эмчээс олгосон нууц үгээ авна.'),
          const _HelpStep(n: '3', text: 'Хоёр мэдээллээ оруулаад “Нэвтрэх” товчийг дарна.'),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFFAF6F8), borderRadius: BorderRadius.circular(13)),
            child: const Text(
              'Нууц үг мартсан бол шинэ нууц үг олгох эсэхийг эмчээсээ лавлаарай. Нууц үгээ бусдад бүү дамжуулаарай.',
              style: TextStyle(fontSize: 11, height: 1.8, color: Color(0xFF816E7D)),
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpStep extends StatelessWidget {
  const _HelpStep({required this.n, required this.text});
  final String n;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: DecoratedBox(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFF2EFF1)))),
        child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Color(0xFFF8E8EF), shape: BoxShape.circle),
                child: Text(n, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFAA6584))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(text, style: const TextStyle(fontSize: 12, height: 1.8, fontWeight: FontWeight.w600, color: Color(0xFF665B69))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
