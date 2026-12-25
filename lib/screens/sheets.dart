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

Future<void> showBpSheet(BuildContext context, AppState state) async {
  final date = TextEditingController(text: todayIso());
  final sys = TextEditingController();
  final dia = TextEditingController();
  final weight = TextEditingController();
  final note = TextEditingController();
  await showEnkhekhSheet(
    context: context,
    title: 'Даралт, жингийн тэмдэглэл',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('Хэмжсэн өдөр'),
        TextField(controller: date, decoration: enkhekhInput('YYYY-MM-DD')),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const FieldLabel('Дээд даралт'), TextField(controller: sys, keyboardType: TextInputType.number, decoration: enkhekhInput('115'))])),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const FieldLabel('Доод даралт'), TextField(controller: dia, keyboardType: TextInputType.number, decoration: enkhekhInput('75'))])),
          ],
        ),
        const SizedBox(height: 14),
        const FieldLabel('Биеийн жин (кг)'),
        TextField(controller: weight, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: enkhekhInput('Хэмжсэн бол')),
        const SizedBox(height: 14),
        const FieldLabel('Тайлбар (сонголттой)'),
        TextField(controller: note, maxLines: 3, decoration: enkhekhInput('Хэмжилтийн нөхцөл, асуух зүйл')),
        const SizedBox(height: 14),
        const WarningCallout('Цусны даралтыг нэг удаа хэмжсэн нь онош биш. 140/90 ба түүнээс дээш бол эмчтэйгээ цаг алдалгүй холбогдоорой; 160/110 ба түүнээс дээш бол яаралтай эмнэлгийн үнэлгээ шаардлагатай.'),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Тэмдэглэл нэмэх',
          expand: true,
          onPressed: () async {
            final bp = (sys.text.isNotEmpty && dia.text.isNotEmpty) ? '${sys.text}/${dia.text}' : '';
            if (bp.isEmpty && weight.text.isEmpty) {
              toast(context, 'Даралт эсвэл жингийн аль нэгийг оруулна уу.', error: true);
              return;
            }
            final err = await state.addMeasurement(Measurement(date: date.text, bp: bp, weight: weight.text, note: note.text));
            if (!context.mounted) return;
            if (err != null) {
              toast(context, err, error: true);
              return;
            }
            Navigator.pop(context);
            toast(context, 'Хэмжилт хадгалагдлаа.');
          },
        ),
      ],
    ),
  );
  date.dispose();
  sys.dispose();
  dia.dispose();
  weight.dispose();
  note.dispose();
}

Future<void> showMoodSheet(BuildContext context, AppState state) async {
  String mood = 'Сайн, тайван';
  final note = TextEditingController();
  await showEnkhekhSheet(
    context: context,
    title: 'Өнөөдрийн мэдрэмж',
    child: StatefulBuilder(
      builder: (ctx, setLocal) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('Өнөөдөр танд ямар байна вэ?'),
            DropdownButtonFormField<String>(
              initialValue: mood,
              decoration: enkhekhInput(''),
              items: const [
                DropdownMenuItem(value: 'Сайн, тайван', child: Text('Сайн, тайван ♡')),
                DropdownMenuItem(value: 'Ядарсан', child: Text('Бага зэрэг ядарсан')),
                DropdownMenuItem(value: 'Түгшүүртэй', child: Text('Санаа зовсон, түгшүүртэй')),
                DropdownMenuItem(value: 'Дотор муухайрсан', child: Text('Дотор муухайрсан')),
                DropdownMenuItem(value: 'Өвдөлт / зовуурьтай', child: Text('Өвдөлт, зовуурьтай')),
                DropdownMenuItem(value: 'Бусад', child: Text('Бусад')),
              ],
              onChanged: (v) => setLocal(() => mood = v ?? mood),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Тэмдэглэл'),
            TextField(controller: note, maxLines: 4, maxLength: 800, decoration: enkhekhInput('Ямар үед эхэлсэн, хэр удаан үргэлжилсэн гэх мэт')),
            const SizedBox(height: 8),
            const WarningCallout('Цус алдалт, хүчтэй өвдөлт, ураг хөдөлгөөн багасах, хараа өөрчлөгдөх зэрэг яаралтай шинж илэрвэл энэ формыг бөглөхөөс өмнө эмнэлэгт хандана уу.'),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Мэдрэмж хадгалах',
              expand: true,
              onPressed: () async {
                if (note.text.trim().isEmpty) {
                  toast(context, 'Тэмдэглэл бичнэ үү.', error: true);
                  return;
                }
                final err = await state.addSymptom(Symptom(date: todayIso(), mood: mood, note: note.text.trim()));
                if (!context.mounted) return;
                if (err != null) {
                  toast(context, err, error: true);
                  return;
                }
                Navigator.pop(context);
                toast(context, 'Мэдрэмж хадгалагдлаа.');
              },
            ),
          ],
        );
      },
    ),
  );
  note.dispose();
}

Future<void> showKickSheet(BuildContext context, AppState state) async {
  final date = TextEditingController(text: todayIso());
  final time = TextEditingController(text: timeHm(DateTime.now()));
  final count = TextEditingController();
  final note = TextEditingController();
  await showEnkhekhSheet(
    context: context,
    title: 'Хүүхдийн хөдөлгөөн тэмдэглэх',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const FieldLabel('Өдөр'), TextField(controller: date, decoration: enkhekhInput('YYYY-MM-DD'))])),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const FieldLabel('Цаг'), TextField(controller: time, decoration: enkhekhInput('10:30'))])),
          ],
        ),
        const SizedBox(height: 14),
        const FieldLabel('Ажиглаж тэмдэглэсэн хөдөлгөөний тоо'),
        TextField(controller: count, keyboardType: TextInputType.number, decoration: enkhekhInput('Жишээ: 6')),
        const SizedBox(height: 14),
        const FieldLabel('Нэмэлт тэмдэглэл'),
        TextField(controller: note, maxLines: 3, decoration: enkhekhInput('Хэзээ, хэрхэн мэдэрсэн тухай')),
        const SizedBox(height: 14),
        const WarningCallout('Чухал: Заавал хүрэх ёстой тогтмол тоо байхгүй. Хүүхдийн хөдөлгөөн урьдынхаас багасах, зогсох, хэв маяг өөрчлөгдвөл шууд эмч, төрөх эмнэлэгтэй холбогдоорой. Тэмдэглэл хөтөлж хүлээж болохгүй.'),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Тэмдэглэл хадгалах',
          expand: true,
          onPressed: () async {
            if (count.text.trim().isEmpty) {
              toast(context, 'Хөдөлгөөний тоо оруулна уу.', error: true);
              return;
            }
            final err = await state.addKick(KickLog(date: date.text, time: time.text, count: count.text.trim(), note: note.text));
            if (!context.mounted) return;
            if (err != null) {
              toast(context, err, error: true);
              return;
            }
            Navigator.pop(context);
            toast(context, 'Хөдөлгөөн тэмдэглэгдлээ.');
          },
        ),
      ],
    ),
  );
  date.dispose();
  time.dispose();
  count.dispose();
  note.dispose();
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
