import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/content.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';
import '../utils/emergency.dart';
import '../widgets/common.dart';

// --------------------------------------------------------------- Information

Future<void> showDangerSheet(BuildContext context) => showEnkhekhSheet(
      context: context,
      title: 'Аюулын шинж',
      child: Builder(
        builder: (ctx) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Эдгээр шинж илэрвэл аппын хариу хүлээхгүй. Яаралтай тусламжийн үйлчилгээ эсвэл жирэмсний хяналтын эмч, төрөх эмнэлэгтэй шууд холбоо барина уу.',
              style: nunito(16, 24, 700, EnkhekhColors.dangerBody),
            ),
            const SizedBox(height: 16),
            DangerButton(label: '$emergencyNumber залгах', icon: Icons.phone_outlined, onPressed: () => callEmergency(ctx)),
            const SizedBox(height: 16),
            for (final (title, detail) in dangerSigns)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: EnkhekhColors.dangerLine))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: nunito(17, 26, 800, EnkhekhColors.dangerText)),
                    const SizedBox(height: 2),
                    Text(detail, style: nunito(15, 22, 600, EnkhekhColors.dangerBody)),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Text('Эх сурвалж: CDC HEAR HER · NHS, Urgent maternal warning signs.', style: nunito(14, 21, 600, EnkhekhColors.sub)),
            const SizedBox(height: 16),
            SecondaryButton(label: 'Хаах', onPressed: () => Navigator.pop(ctx)),
          ],
        ),
      ),
    );

Future<void> showArticleSheet(BuildContext context, AdviceArticle a) => showEnkhekhSheet(
      context: context,
      title: a.title,
      child: Builder(
        builder: (ctx) {
          final c = ctx.colors;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, point) in a.points.indexed) ...[
                if (i > 0) const SizedBox(height: 14),
                NumberedPoint(number: i + 1, text: point),
              ],
              const SizedBox(height: 16),
              AppCard(
                radius: 18,
                color: EnkhekhColors.goodBg,
                borderColor: EnkhekhColors.goodBorder,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                child: Text(a.keyNote, style: nunito(16, 24, 700, EnkhekhColors.goodBody)),
              ),
              const SizedBox(height: 4),
              Semantics(
                link: true,
                child: InkWell(
                  onTap: () => launchUrl(Uri.parse(a.url), mode: LaunchMode.externalApplication),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      heightFactor: 1,
                      child: Text(
                        'Эх сурвалж: ${a.source}',
                        style: nunito(15, 22, 700, c.strong)
                            .copyWith(decoration: TextDecoration.underline, decorationColor: c.strong),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Хувийн эмчилгээний заавар биш. Өвчин, хүндрэлтэй үед хянаж буй эмчээсээ зөвлөгөө аваарай.',
                style: nunito(14, 21, 600, EnkhekhColors.sub),
              ),
              const SizedBox(height: 16),
              PrimaryButton(label: 'Ойлголоо', onPressed: () => Navigator.pop(ctx)),
            ],
          );
        },
      ),
    );

Future<void> showReferralSheet(BuildContext context, Referral r) {
  final completed = r.status == 'completed';
  final overdue = !completed && r.dueDate.compareTo(todayIso()) < 0;
  return showEnkhekhSheet(
    context: context,
    title: completed
        ? 'Дүүргийн үзлэгт хамрагдсан'
        : overdue
            ? 'Хугацаа хэтэрсэн — эргэн холбогдоорой'
            : 'Дүүргийн эмнэлэгт очиж үзүүлэх шаардлагатай',
    child: Builder(
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            completed
                ? 'Таны дүүргийн үзлэг бүртгэгдсэн байна. Эмчийн зөвлөгөөг “Өмнөх үзлэг” хэсгээс хараарай.'
                : 'Хорооны эмчийн өгсөн илгээх бичгийн хугацаанд дүүргийн эмнэлэгт очиж нарийн мэргэжлийн үзлэгт хамрагдах ёстой.',
            style: nunito(16, 24, 600, EnkhekhColors.body),
          ),
          const SizedBox(height: 16),
          RowsCard(
            rows: [
              InfoRow(label: 'Очих хугацаа', value: niceDate(r.dueDate)),
              InfoRow(label: 'Илгээсэн өдөр', value: niceDate(r.createdAt)),
              InfoRow(label: 'Шалтгаан', value: r.reason.isEmpty ? '—' : r.reason),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Ойлголоо', onPressed: () => Navigator.pop(ctx)),
        ],
      ),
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

// ------------------------------------------------------------------- Profile

String genderLabel(String gender) => switch (gender) { 'girl' => 'Охин', 'boy' => 'Хүү', _ => 'Тодорхойгүй' };

Future<void> showProfileSheet(BuildContext context, AppState state) =>
    showEnkhekhSheet(context: context, title: 'Хүүхдийн хүйс', child: _GenderForm(state: state));

class _GenderForm extends StatefulWidget {
  const _GenderForm({required this.state});
  final AppState state;

  @override
  State<_GenderForm> createState() => _GenderFormState();
}

class _GenderFormState extends State<_GenderForm> with _SheetSaver {
  late String _gender = switch (widget.state.patient.gender) { 'girl' => 'girl', 'boy' => 'boy', _ => 'unknown' };

  Widget _choice(String value, Color swatch) {
    final c = context.colors;
    final selected = value == _gender;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.soft : EnkhekhColors.paper,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: selected ? c.fill : EnkhekhColors.choiceBorder, width: selected ? 2 : 1.5),
        ),
        child: InkWell(
          onTap: () => setState(() => _gender = value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  Container(width: 30, height: 30, decoration: BoxDecoration(color: swatch, shape: BoxShape.circle)),
                  const SizedBox(width: 14),
                  Expanded(child: Text(genderLabel(value), style: nunito(17, 26, 800))),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: selected ? c.fill : EnkhekhColors.paper,
                      shape: BoxShape.circle,
                      border: Border.all(color: selected ? c.fill : EnkhekhColors.fieldBorder, width: 2),
                    ),
                    child: selected ? const Icon(Icons.check_rounded, size: 18, color: EnkhekhColors.paper) : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Эмч баталгаажуулсан үед сонгоорой. Аппын өнгө дагаж өөрчлөгдөнө.', style: nunito(16, 24, 600, EnkhekhColors.body)),
          const SizedBox(height: 16),
          _choice('unknown', EnkhekhColors.swatchUnknown),
          const SizedBox(height: 10),
          _choice('girl', EnkhekhColors.swatchGirl),
          const SizedBox(height: 10),
          _choice('boy', EnkhekhColors.swatchBoy),
          const SizedBox(height: 16),
          SheetError(error),
          PrimaryButton(
            label: 'Хадгалах',
            busy: busy,
            onPressed: () => save(() => widget.state.setGender(_gender), done: 'Мэдээлэл серверт хадгалагдлаа.'),
          ),
        ],
      );
}

Future<void> showLogoutSheet(BuildContext context, AppState state) => showEnkhekhSheet(
      context: context,
      title: 'Гарах уу?',
      closeButton: false,
      child: Builder(
        builder: (ctx) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Дахин ороход утасны дугаар, нууц үг хэрэгтэй.', style: nunito(16, 24, 600, EnkhekhColors.body)),
            const SizedBox(height: 16),
            DangerButton(
              label: 'Гарах',
              onPressed: () {
                Navigator.pop(ctx);
                state.logout();
              },
            ),
            const SizedBox(height: 10),
            SecondaryButton(label: 'Болих', onPressed: () => Navigator.pop(ctx)),
          ],
        ),
      ),
    );

// ----------------------------------------------------------------- Questions

const notUrgentNote = 'Энэ нь яаралтай тусламжийн суваг биш. Шинж тэмдэг хүнд эсвэл хурц байвал эмчид шууд хандаарай.';

Future<void> showQuestionSheet(BuildContext context, Question q) {
  Widget bubble({required String from, required String text, required bool reply}) => AppCard(
        color: reply ? EnkhekhColors.goodBg : EnkhekhColors.neutral,
        borderColor: reply ? EnkhekhColors.goodBorder : EnkhekhColors.neutral,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(from, style: nunito(14, 21, 700, reply ? EnkhekhColors.goodText : EnkhekhColors.sub)),
            Text(text, style: nunito(17, 26, 600, reply ? EnkhekhColors.goodBody : EnkhekhColors.ink)),
          ],
        ),
      );

  return showEnkhekhSheet(
    context: context,
    title: 'Миний асуулт',
    child: Builder(
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bubble(
            from: ['Та', shortDate(isoDay(q.createdAt)), if (q.category.isNotEmpty) q.category].join(' · '),
            text: q.text,
            reply: false,
          ),
          const SizedBox(height: 16),
          if (q.status == 'answered')
            bubble(from: q.repliedBy.isEmpty ? 'Хорооны эмч' : q.repliedBy, text: q.reply, reply: true)
          else
            Text(
              'Таны асуулт хорооны эмчид илгээгдсэн. Хариу ирэхэд “Миний асуултууд” хэсэгт харагдана.',
              style: nunito(16, 24, 600, EnkhekhColors.body),
            ),
          const SizedBox(height: 16),
          SecondaryButton(label: 'Хаах', onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    ),
  );
}

Future<void> showAskSheet(BuildContext context, AppState state) =>
    showEnkhekhSheet(context: context, title: 'Асуулт бичих', child: _AskForm(state: state));

class _AskForm extends StatefulWidget {
  const _AskForm({required this.state});
  final AppState state;

  @override
  State<_AskForm> createState() => _AskFormState();
}

class _AskFormState extends State<_AskForm> with _SheetSaver {
  final _text = TextEditingController();
  String _category = questionCategories.first;
  String? _textError;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.length < 8 || text.length > 1500) {
      setState(() => _textError = 'Асуултаа 8–1500 тэмдэгтээр бичнэ үү.');
      return;
    }
    save(() => widget.state.addQuestion(_category, text), done: 'Асуулт хариуцсан хорооны эмчид илгээгдлээ.');
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Юуны тухай вэ?', style: nunito(16, 24, 700)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final cat in questionCategories)
                Pill(label: cat, selected: cat == _category, onTap: () => setState(() => _category = cat)),
            ],
          ),
          const SizedBox(height: 16),
          EnkField(
            label: 'Асуулт',
            controller: _text,
            hint: 'Сайн байна уу, эмч ээ. Би ...',
            error: _textError,
            minLines: 4,
            maxLines: 8,
            maxLength: 1500,
            height: 150,
            onChanged: (_) {
              if (_textError != null) setState(() => _textError = null);
            },
          ),
          const SizedBox(height: 8),
          Text('Энд шаардлагагүй хувийн мэдээлэл бүү оруулаарай.', style: nunito(14, 21, 600, EnkhekhColors.sub)),
          const SizedBox(height: 16),
          const WarningCallout(notUrgentNote),
          const SizedBox(height: 16),
          SheetError(error),
          PrimaryButton(label: 'Илгээх', busy: busy, onPressed: _send),
        ],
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
