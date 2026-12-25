import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/content.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';

Future<void> showDangerSheet(BuildContext context) {
  return showEnkhekhSheet(
    context: context,
    title: 'Яаралтай анхаарах шинжүүд',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WarningCallout('Эдгээр шинж илэрвэл аппын хариу хүлээхгүй. Яаралтай тусламжийн үйлчилгээ эсвэл жирэмсний хяналтын эмч, төрөх эмнэлэгтэй шууд холбоо барина уу.'),
        const SizedBox(height: 16),
        for (final item in dangerSigns) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFAFA),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFF4E3E3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFC55D67), size: 19),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFAD5360))),
                      const SizedBox(height: 4),
                      Text(item.$2, style: const TextStyle(fontSize: 11, height: 1.6, color: Color(0xFF867782))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text('Эх сурвалж: CDC HEAR HER · NHS, Urgent maternal warning signs.', style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
        const SizedBox(height: 15),
        PrimaryButton(label: 'Ойлголоо', expand: true, onPressed: () => Navigator.pop(context)),
      ],
    ),
  );
}

Future<void> showArticleSheet(BuildContext context, AdviceArticle a) {
  return showEnkhekhSheet(
    context: context,
    title: a.title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${a.label} · ${a.mins}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.secondary)),
        const SizedBox(height: 8),
        Text(a.desc, style: TextStyle(fontSize: 12, height: 1.65, color: Theme.of(context).hintColor)),
        const SizedBox(height: 16),
        for (var i = 0; i < a.points.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 25,
                  height: 25,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text('${i + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.secondary)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(a.points[i], style: const TextStyle(fontSize: 12, height: 1.75, color: Color(0xFF695C68)))),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF2FAF6),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFCFEBD0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.favorite, size: 17, color: Theme.of(context).colorScheme.secondary),
              const SizedBox(width: 9),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 12, height: 1.7, color: Color(0xFF46796D)),
                    children: [
                      const TextSpan(text: 'Хамгийн гол нь\n', style: TextStyle(fontWeight: FontWeight.w800)),
                      TextSpan(text: a.keyNote),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: () => launchUrl(Uri.parse(a.url), mode: LaunchMode.externalApplication),
          child: Text('Эх сурвалж: ${a.source} ↗', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.secondary)),
        ),
        const SizedBox(height: 14),
        Text('Хувийн эмчилгээний заавар биш. Өвчин, хүндрэлтэй үед хянаж буй эмчээсээ зөвлөгөө аваарай.', style: TextStyle(fontSize: 10, height: 1.7, color: Theme.of(context).hintColor)),
        const SizedBox(height: 12),
        PrimaryButton(label: 'Ойлголоо', expand: true, onPressed: () => Navigator.pop(context)),
      ],
    ),
  );
}

// --------------------------------------------------------------------- Forms

Future<void> showBpSheet(BuildContext context, AppState state) =>
    showEnkhekhSheet(context: context, title: 'Даралт, жин', child: _BpForm(state: state));

Future<void> showMoodSheet(BuildContext context, AppState state) =>
    showEnkhekhSheet(context: context, title: 'Өнөөдөр ямар байна?', child: _MoodForm(state: state));

Future<void> showKickSheet(BuildContext context, AppState state) =>
    showEnkhekhSheet(context: context, title: 'Хүүхдийн хөдөлгөөн', child: _KickForm(state: state));

/// The value that is saved, and what the button says.
const _moods = [
  ('Сайн, тайван', 'Сайн, тайван'),
  ('Ядарсан', 'Бага зэрэг ядарсан'),
  ('Түгшүүртэй', 'Санаа зовсон, түгшүүртэй'),
  ('Дотор муухайрсан', 'Дотор муухайрсан'),
  ('Өвдөлт / зовуурьтай', 'Өвдөлт, зовуурьтай'),
  ('Бусад', 'Бусад'),
];

String moodLabel(String value) {
  for (final (saved, label) in _moods) {
    if (saved == value) return label;
  }
  return value;
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.date, required this.onChanged});
  final String date;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => PickerRow(
        icon: Icons.calendar_today_outlined,
        label: 'Өдөр',
        value: date == todayIso() ? 'Өнөөдөр' : shortDate(date),
        onTap: () async {
          final now = DateTime.now();
          final picked = await showDatePicker(
            context: context,
            initialDate: parseIso(date),
            firstDate: DateTime(now.year - 1, now.month, now.day),
            lastDate: now,
            confirmText: 'Сонгох',
          );
          if (picked != null) onChanged(isoDate(picked));
        },
      );
}

class _BpForm extends StatefulWidget {
  const _BpForm({required this.state});
  final AppState state;

  @override
  State<_BpForm> createState() => _BpFormState();
}

class _BpFormState extends State<_BpForm> with _SheetSaver {
  final _sys = TextEditingController();
  final _dia = TextEditingController();
  final _weight = TextEditingController();
  final _note = TextEditingController();
  String _date = todayIso();
  String? _bpError;
  String? _emptyError;

  @override
  void dispose() {
    for (final c in [_sys, _dia, _weight, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  void _clearErrors(String _) {
    if (_bpError != null || _emptyError != null) setState(() => _bpError = _emptyError = null);
  }

  void _save() {
    final sys = _sys.text;
    final dia = _dia.text;
    // "64." is a weight that was not typed to the end.
    final weight = _weight.text.replaceFirst(RegExp(r'\.$'), '');
    setState(() {
      _bpError = sys.isEmpty != dia.isEmpty ? 'Дээд, доод даралтыг хоёуланг нь оруулна уу.' : null;
      _emptyError = sys.isEmpty && dia.isEmpty && weight.isEmpty ? 'Даралт эсвэл жингийн аль нэгийг оруулна уу.' : null;
    });
    if (_bpError != null || _emptyError != null) return;
    save(
      () => widget.state.addMeasurement(
        Measurement(date: _date, bp: sys.isEmpty ? '' : '$sys/$dia', weight: weight, note: _note.text),
      ),
      done: 'Хэмжилт хадгалагдлаа.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final empty = _emptyError != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DateRow(date: _date, onChanged: (d) => setState(() => _date = d)),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, (label, controller, hint)) in [
              ('Дээд даралт', _sys, '115'),
              ('Доод даралт', _dia, '75'),
            ].indexed) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(
                child: EnkField(
                  label: label,
                  controller: controller,
                  hint: hint,
                  invalid: empty || (_bpError != null && controller.text.isEmpty),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [DigitFormatter(maxLength: 3)],
                  onChanged: _clearErrors,
                ),
              ),
            ],
          ],
        ),
        FieldError(_bpError),
        const SizedBox(height: 16),
        EnkField(
          label: 'Жин',
          controller: _weight,
          hint: '64',
          error: _emptyError,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          inputFormatters: [DecimalFormatter()],
          onChanged: _clearErrors,
          suffix: Padding(
            padding: const EdgeInsets.only(right: 17),
            child: Align(
              alignment: Alignment.centerRight,
              widthFactor: 1,
              heightFactor: 1,
              child: Text('кг', style: nunito(16, 24, 700, EnkhekhColors.sub)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        EnkField(
          label: 'Тайлбар (заавал биш)',
          controller: _note,
          hint: 'Асуух зүйл, нөхцөл',
          minLines: 2,
          maxLines: 4,
          height: 84,
        ),
        const SizedBox(height: 16),
        const WarningCallout('Цусны даралтыг нэг удаа хэмжсэн нь онош биш. 140/90 ба түүнээс дээш бол эмчтэйгээ цаг алдалгүй холбогдоорой; 160/110 ба түүнээс дээш бол яаралтай эмнэлгийн үнэлгээ шаардлагатай.'),
        const SizedBox(height: 16),
        SheetError(error),
        PrimaryButton(label: 'Хадгалах', busy: busy, onPressed: _save),
      ],
    );
  }
}

class _MoodForm extends StatefulWidget {
  const _MoodForm({required this.state});
  final AppState state;

  @override
  State<_MoodForm> createState() => _MoodFormState();
}

class _MoodFormState extends State<_MoodForm> with _SheetSaver {
  final _note = TextEditingController();
  String _mood = _moods.first.$1;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Widget _choice((String, String) mood) {
    final c = context.colors;
    final (value, label) = mood;
    final selected = value == _mood;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.soft : EnkhekhColors.paper,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? c.fill : EnkhekhColors.choiceBorder, width: selected ? 2 : 1.5),
        ),
        child: InkWell(
          onTap: () => setState(() => _mood = value),
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            alignment: Alignment.center,
            child: Text(label, textAlign: TextAlign.center, style: nunito(16, 21, 800, selected ? c.strong : EnkhekhColors.ink)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _moods.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _choice(_moods[i])),
                const SizedBox(width: 10),
                Expanded(child: _choice(_moods[i + 1])),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        EnkField(
          label: 'Тэмдэглэл (заавал биш)',
          controller: _note,
          hint: 'Хэзээ эхэлсэн, хэр удсан',
          minLines: 2,
          maxLines: 5,
          maxLength: 800,
          height: 96,
        ),
        const SizedBox(height: 16),
        const WarningCallout('Цус алдалт, хүчтэй өвдөлт, ураг хөдөлгөөн багасах, хараа өөрчлөгдөх зэрэг яаралтай шинж илэрвэл энэ формыг бөглөхөөс өмнө эмнэлэгт хандана уу.'),
        const SizedBox(height: 16),
        SheetError(error),
        PrimaryButton(
          label: 'Хадгалах',
          busy: busy,
          onPressed: () => save(
            () => widget.state.addSymptom(Symptom(date: todayIso(), mood: _mood, note: _note.text.trim())),
            done: 'Мэдрэмж хадгалагдлаа.',
          ),
        ),
      ],
    );
  }
}

class _KickForm extends StatefulWidget {
  const _KickForm({required this.state});
  final AppState state;

  @override
  State<_KickForm> createState() => _KickFormState();
}

class _KickFormState extends State<_KickForm> with _SheetSaver {
  final _count = TextEditingController(text: '0');
  final _note = TextEditingController();
  String _date = todayIso();
  String _time = timeHm(DateTime.now());
  String? _countError;

  int get _value => int.tryParse(_count.text) ?? 0;

  @override
  void dispose() {
    _count.dispose();
    _note.dispose();
    super.dispose();
  }

  void _step(int by) => setState(() {
        _count.text = '${(_value + by).clamp(0, 999)}';
        _countError = null;
      });

  Future<void> _pickTime() async {
    final parts = _time.split(':');
    final picked = await showTimePicker(
      context: context,
      confirmText: 'Сонгох',
      initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked != null) setState(() => _time = timeHm(DateTime(2000, 1, 1, picked.hour, picked.minute)));
  }

  void _save() {
    if (_value <= 0) {
      setState(() => _countError = 'Хөдөлгөөний тоо оруулна уу.');
      return;
    }
    save(
      () => widget.state.addKick(KickLog(date: _date, time: _time, count: '$_value', note: _note.text)),
      done: 'Хөдөлгөөн тэмдэглэгдлээ.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget step(IconData icon, String label, int by) => SquareIconButton(
          icon: icon,
          label: label,
          size: 64,
          radius: 20,
          iconSize: 32,
          bg: c.soft,
          bordered: false,
          onTap: by < 0 && _value == 0 ? null : () => _step(by),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DateRow(date: _date, onChanged: (d) => setState(() => _date = d)),
        const SizedBox(height: 10),
        PickerRow(icon: Icons.schedule_rounded, label: 'Цаг', value: _time, onTap: _pickTime),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              step(Icons.remove_rounded, 'Хасах', -1),
              Expanded(
                child: Column(
                  children: [
                    Semantics(
                      label: 'Хөдөлгөөний тоо',
                      child: TextField(
                        controller: _count,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [DigitFormatter(maxLength: 3)],
                        style: nunito(48, 65, 800, c.strong),
                        decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
                        onTap: () => _count.selection = TextSelection(baseOffset: 0, extentOffset: _count.text.length),
                        onChanged: (_) => setState(() => _countError = null),
                      ),
                    ),
                    Text('удаа', style: nunito(16, 24, 700, EnkhekhColors.sub)),
                  ],
                ),
              ),
              step(Icons.add_rounded, 'Нэмэх', 1),
            ],
          ),
        ),
        Center(child: FieldError(_countError, top: 0)),
        const SizedBox(height: 16),
        EnkField(
          label: 'Тэмдэглэл (заавал биш)',
          controller: _note,
          hint: 'Хэзээ, хэрхэн мэдэрсэн',
          minLines: 2,
          maxLines: 4,
          height: 84,
        ),
        const SizedBox(height: 16),
        const WarningCallout('Чухал: Заавал хүрэх ёстой тогтмол тоо байхгүй. Хүүхдийн хөдөлгөөн урьдынхаас багасах, зогсох, хэв маяг өөрчлөгдвөл шууд эмч, төрөх эмнэлэгтэй холбогдоорой. Тэмдэглэл хөтөлж хүлээж болохгүй.'),
        const SizedBox(height: 16),
        SheetError(error),
        PrimaryButton(label: 'Хадгалах', busy: busy, onPressed: _save),
      ],
    );
  }
}

Future<void> showProfileSheet(BuildContext context, AppState state) async {
  var gender = state.patient.gender;
  await showEnkhekhSheet(
    context: context,
    title: 'Миний жирэмсний мэдээлэл',
    child: StatefulBuilder(
      builder: (ctx, setLocal) {
        Widget choice(String value, String emoji, String title, String sub) {
          final selected = gender == value;
          return Expanded(
            child: GestureDetector(
              onTap: () => setLocal(() => gender = value),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
                decoration: BoxDecoration(
                  color: selected ? Theme.of(ctx).colorScheme.primary.withValues(alpha: 0.12) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: selected ? Theme.of(ctx).colorScheme.primary : Theme.of(ctx).dividerColor),
                ),
                child: Column(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 25)),
                    const SizedBox(height: 5),
                    Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: selected ? Theme.of(ctx).colorScheme.secondary : Theme.of(ctx).hintColor)),
                    Text(sub, textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Theme.of(ctx).hintColor)),
                  ],
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(13),
              margin: const EdgeInsets.only(bottom: 17),
              decoration: BoxDecoration(color: const Color(0xFFFFFAF5), borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFF3E0D7))),
              child: const Text('Нэр, ССТ, төрөх өдрийг зөвхөн хорооны эмч засана. Та хүүхдийн хүйсийг эндээс серверт хадгална.', style: TextStyle(fontSize: 11, height: 1.7, color: Color(0xFF9E735F))),
            ),
            const FieldLabel('Эхийн нэр'),
            Text(state.patient.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            const FieldLabel('Сүүлийн сарын тэмдгийн эхний өдөр'),
            Text(state.patient.lmp, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            const FieldLabel('Хүүхдийн хүйс'),
            Row(children: [
              choice('unknown', '♡', 'Тодорхойгүй', 'Neutral'),
              const SizedBox(width: 8),
              choice('girl', '👸', 'Гүнж · ягаан', 'Princess'),
              const SizedBox(width: 8),
              choice('boy', '🤴', 'Ханхүү · цэнхэр', 'Prince'),
            ]),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Хүйс хадгалах',
              expand: true,
              onPressed: () async {
                final err = await state.setGender(gender);
                if (!context.mounted) return;
                if (err != null) {
                  toast(context, err, error: true);
                  return;
                }
                Navigator.pop(context);
                toast(context, 'Мэдээлэл серверт хадгалагдлаа.');
              },
            ),
          ],
        );
      },
    ),
  );
}

Future<void> showAskSheet(BuildContext context, AppState state) async {
  String cat = questionCategories.first;
  final text = TextEditingController();
  await showEnkhekhSheet(
    context: context,
    title: 'Эмчээс асуух',
    child: StatefulBuilder(
      builder: (ctx, setLocal) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(color: const Color(0xFFFFF6E9), borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFFF3DDBC))),
              child: const Text('Энэ нь яаралтай тусламжийн суваг биш. Шинж тэмдэг хүнд эсвэл хурц байвал эмчид шууд хандаарай.', style: TextStyle(fontSize: 11, height: 1.75, color: Color(0xFF91652A))),
            ),
            const SizedBox(height: 15),
            const FieldLabel('Асуултын төрөл'),
            DropdownButtonFormField<String>(
              initialValue: cat,
              decoration: enkhekhInput(''),
              items: [for (final c in questionCategories) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => setLocal(() => cat = v ?? cat),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Эмчээс юу асуух вэ?'),
            TextField(controller: text, maxLines: 6, maxLength: 1500, decoration: enkhekhInput('Сайн байна уу, эмч ээ. Би ...')),
            Text('8–1500 тэмдэгт · Энд шаардлагагүй хувийн мэдээлэл бүү оруулаарай.', style: TextStyle(fontSize: 11, color: Theme.of(ctx).hintColor)),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Асуулт илгээх',
              expand: true,
              onPressed: () async {
                final t = text.text.trim();
                if (t.length < 8) {
                  toast(context, 'Асуултаа 8–1500 тэмдэгтээр бичнэ үү.', error: true);
                  return;
                }
                final err = await state.addQuestion(cat, t);
                if (!context.mounted) return;
                if (err != null) {
                  toast(context, err, error: true);
                  return;
                }
                Navigator.pop(context);
                toast(context, 'Асуулт хариуцсан хорооны эмчид илгээгдлээ.');
              },
            ),
          ],
        );
      },
    ),
  );
  text.dispose();
}

Future<void> showReferralSheet(BuildContext context, Referral r) {
  final completed = r.status == 'completed';
  final overdue = !completed && r.dueDate.compareTo(todayIso()) < 0;
  return showEnkhekhSheet(
    context: context,
    title: 'Дүүргийн үзлэгийн сануулга',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: completed ? const [Color(0xFFEAF9F1), Colors.white] : const [Color(0xFFFFF2E9), Colors.white]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: completed ? const Color(0xFFD0EADD) : const Color(0xFFF3DFD0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('ДҮҮРГИЙН ХЯНАЛТ'),
              const SizedBox(height: 9),
              Text(
                completed
                    ? '✓ Дүүргийн үзлэгт хамрагдсан'
                    : overdue
                        ? '! Хугацаа хэтэрсэн — эргэн холбогдоорой'
                        : 'Дүүргийн эмнэлэгт очиж үзүүлэх шаардлагатай',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                completed
                    ? 'Таны дүүргийн үзлэг бүртгэгдсэн байна. Эмчийн зөвлөгөөг “Өмнөх үзлэг” хэсгээс хараарай.'
                    : 'Хорооны эмчийн өгсөн илгээх бичгийн хугацаанд дүүргийн эмнэлэгт очиж нарийн мэргэжлийн үзлэгт хамрагдах ёстой.',
                style: TextStyle(fontSize: 12, height: 1.8, color: Theme.of(context).hintColor),
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(child: _tile(context, 'Илгээсэн өдөр', niceDate(r.createdAt))),
            const SizedBox(width: 10),
            Expanded(child: _tile(context, 'Очих хугацаа', niceDate(r.dueDate))),
          ],
        ),
        const SizedBox(height: 10),
        _tile(context, 'Шалтгаан', r.reason.isEmpty ? '—' : r.reason),
        const SizedBox(height: 16),
        PrimaryButton(label: 'Хаах', expand: true, onPressed: () => Navigator.pop(context)),
      ],
    ),
  );
}

Widget _tile(BuildContext context, String k, String v) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: const Color(0xFFF7F9FA), borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFFE9EDF0))),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(k, style: const TextStyle(fontSize: 10, color: Color(0xFF9BA5B0))),
        const SizedBox(height: 7),
        Text(v, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
      ],
    ),
  );
}

// ----------------------------------------------------------------- Past visit

Future<void> showVisitSheet(BuildContext context, AppState state, Visit v) =>
    showEnkhekhSheet(context: context, title: 'Үзлэгийн дэлгэрэнгүй', child: _VisitDetail(state: state, visit: v));

class _VisitDetail extends StatefulWidget {
  const _VisitDetail({required this.state, required this.visit});
  final AppState state;
  final Visit visit;

  @override
  State<_VisitDetail> createState() => _VisitDetailState();
}

class _VisitDetailState extends State<_VisitDetail> with _SheetSaver {
  @override
  Widget build(BuildContext context) {
    final v = widget.visit;
    final meds = widget.state.patient.medsForVisit(v);
    final body = nunito(16, 24, 600, EnkhekhColors.body);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(niceDate(v.date), style: nunito(15, 22, 700, EnkhekhColors.sub)),
        const SizedBox(height: 2),
        Text(v.title, style: nunito(20, 27, 800)),
        const SizedBox(height: 2),
        Text(v.author.isEmpty ? 'Хянаж буй эмч' : v.author, style: body),
        if (v.bp.isNotEmpty || v.weight.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              if (v.bp.isNotEmpty) Expanded(child: _ValueTile(label: 'Даралт', value: v.bp)),
              if (v.bp.isNotEmpty && v.weight.isNotEmpty) const SizedBox(width: 10),
              if (v.weight.isNotEmpty) Expanded(child: _ValueTile(label: 'Жин', value: '${v.weight} кг')),
            ],
          ),
        ],
        if (v.fhr.isNotEmpty) ...[
          const SizedBox(height: 10),
          _ValueTile(label: 'Хүүхдийн зүрхний цохилт', value: '${v.fhr} /мин'),
        ],
        if (v.advice.isNotEmpty) _Section(title: 'Танд өгсөн зөвлөгөө', child: Text(v.advice, style: body)),
        if (meds.isNotEmpty)
          _Section(
            title: 'Эм',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, m) in meds.indexed) ...[
                  if (i > 0) const SizedBox(height: 10),
                  Text(
                    [m.name, m.strength, m.dose, m.frequency, m.duration].where((x) => x.isNotEmpty).join(' · '),
                    style: body,
                  ),
                  if (m.instructions.isNotEmpty) Text(m.instructions, style: nunito(15, 22, 600, EnkhekhColors.sub)),
                ],
              ],
            ),
          ),
        if (v.tests.isNotEmpty) _Section(title: 'Шинжилгээ, илгээх бичиг', child: Text(v.tests, style: body)),
        if (v.note.isNotEmpty) _Section(title: 'Эмчийн тэмдэглэл', child: Text(v.note, style: body)),
        const SizedBox(height: 16),
        SheetError(error),
        if (v.ack)
          SecondaryButton(label: 'Хаах', onPressed: () => Navigator.pop(context))
        else
          PrimaryButton(
            label: 'Заавартай танилцлаа',
            icon: Icons.check_rounded,
            busy: busy,
            onPressed: () => save(() => widget.state.ackVisit(v.id), done: 'Заавартай танилцлаа.'),
          ),
      ],
    );
  }
}

class _ValueTile extends StatelessWidget {
  const _ValueTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: context.colors.soft, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: nunito(14, 21, 700, EnkhekhColors.sub)),
            Text(value, style: nunito(18, 27, 800)),
          ],
        ),
      );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.only(top: 14),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.line))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: nunito(17, 26, 800, context.colors.strong)),
            const SizedBox(height: 4),
            child,
          ],
        ),
      );
}

// -------------------------------------------------------------------- Saving

/// Saves from inside a sheet: one save at a time, the error stays in the sheet,
/// and success closes it and shows a toast on the page below.
mixin _SheetSaver<T extends StatefulWidget> on State<T> {
  bool busy = false;
  String? error;

  Future<void> save(Future<String?> Function() action, {required String done}) async {
    if (busy) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    final err = await guarded(action);
    if (!mounted) {
      // The sheet was closed while saving: still tell her how it ended.
      toastOn(messenger, err ?? done, error: err != null);
      return;
    }
    if (err != null) {
      setState(() {
        busy = false;
        error = err;
      });
      return;
    }
    navigator.pop();
    toastOn(messenger, done);
  }
}

/// Error text right above the save button.
class SheetError extends StatelessWidget {
  const SheetError(this.message, {super.key});
  final String? message;

  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(padding: const EdgeInsets.only(bottom: 12), child: FieldError(message, top: 0));
}
