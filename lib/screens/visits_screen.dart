import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';

class VisitsScreen extends StatelessWidget {
  const VisitsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = state.patient;
    final upcoming = p.appointments.where((a) => a.status == 'planned' && a.date.compareTo(todayIso()) >= 0).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final history = [...p.visits]..sort((a, b) => b.date.compareTo(a.date));

    return ListView(
      primary: false,
      padding: tabListPadding(context),
      children: [
        const PageIntro(
          eyebrow: 'ЭХИЙН ЦАХИМ ДЭВТЭР',
          title: 'Миний үзлэгүүд',
          desc: 'Товлосон үзлэг, өмнөх хяналт болон эмчийн заавар нэг дор.',
        ),
        AppCard(
          gradient: LinearGradient(colors: [state.colors.soft, Colors.white]),
          child: Row(
            children: [
              IconBox(icon: Icons.monitor_heart_outlined, size: 42),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Таны жирэмсний хяналт', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    Text('Эмчээс товлосон уулзалтууд болон үзлэгийн цахим түүх', style: TextStyle(fontSize: 11, height: 1.65, color: Color(0xFF8D8291))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(color: const Color(0xFFF1EDF1), borderRadius: BorderRadius.circular(18), border: Border.all(color: state.colors.line)),
          child: Row(
            children: [
              _seg(context, 'upcoming', 'Удахгүй болох', upcoming.length, Icons.calendar_today),
              _seg(context, 'history', 'Өмнөх үзлэг', history.length, Icons.assignment_turned_in_outlined),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (state.visitSection == 'upcoming') _upcoming(context, upcoming, p) else _history(context, history),
      ],
    );
  }

  Widget _seg(BuildContext context, String key, String label, int count, IconData icon) {
    final active = state.visitSection == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => state.setVisitSection(key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: active ? const [BoxShadow(color: Color(0x10493145), blurRadius: 15, offset: Offset(0, 4))] : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: active ? state.colors.strong : const Color(0xFF817B87)),
              const SizedBox(width: 7),
              Flexible(child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: active ? state.colors.strong : const Color(0xFF817B87)))),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(color: active ? state.colors.soft : const Color(0xB0FFFFFF), borderRadius: BorderRadius.circular(50)),
                child: Text('$count', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _upcoming(BuildContext context, List<Appointment> all, Patient p) {
    if (all.isEmpty) {
      return EmptyState(
        icon: Icons.calendar_today,
        title: 'Удахгүй болох үзлэг алга',
        desc: 'Таны хяналтын эмч шинэ үзлэг товлоход энд автоматаар харагдана.',
        action: 'Өмнөх үзлэгээ харах',
        onAction: () => state.setVisitSection('history'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: Text('Таны дараагийн үзлэг ♡', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
            BadgeChip('${all.length} тов', good: true),
          ],
        ),
        const SizedBox(height: 14),
        _heroAppt(context, all.first),
        if (all.length > 1) ...[
          const SizedBox(height: 14),
          const Text('Бусад товлолт', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (final a in all.skip(1)) _smallAppt(context, a),
        ],
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Үзлэгтээ бэлдэх', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text('Өөрийн тэмдэглэсэн хийх ажлууд. Таны эмчийн тусгай зааврыг орлохгүй.', style: TextStyle(fontSize: 11, height: 1.6, color: Theme.of(context).hintColor)),
              const SizedBox(height: 8),
              if (p.tasks.isEmpty)
                const Text('Өмнөх шинжилгээний хариу, асуух асуултаа авч очих эсэхийг эмчээсээ лавлаарай.', style: TextStyle(fontSize: 11))
              else
                for (final t in p.tasks.take(4))
                  CheckboxListTile(
                    value: t.done,
                    onChanged: (_) async {
                      final err = await state.toggleTask(t.id);
                      if (context.mounted && err != null) toast(context, err, error: true);
                    },
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(t.label, style: TextStyle(fontSize: 11, decoration: t.done ? TextDecoration.lineThrough : null)),
                  ),
              TextButton(
                onPressed: () => state.setTab(MomTab.journal),
                child: const Text('Миний тэмдэглэл →', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heroAppt(BuildContext context, Appointment a) {
    final d = parseIso(a.date);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BadgeChip('Хамгийн ойрын товлолт · ${_timeLeft(a)}', good: true),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 74,
                height: 83,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [state.colors.soft, Colors.white]),
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: state.colors.line),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${d.day}', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -2, color: state.colors.strong)),
                    Text('${d.month}-р сар', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: state.colors.primary)),
                  ],
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ЭМЧИЙН ХЯНАЛТ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: state.colors.primary)),
                    Text(a.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.36)),
                    Text(niceDate(a.date), style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 30),
          _kv(Icons.schedule, a.time.isEmpty ? 'Цаг тодорхойгүй' : a.time, 'Үзлэгийн цаг'),
          const SizedBox(height: 10),
          _kv(Icons.home_outlined, a.place.isEmpty ? 'Байршил тодорхойгүй' : a.place, 'Үзлэгийн байршил'),
          const SizedBox(height: 17),
          PrimaryButton(label: 'Үзлэгийн дэлгэрэнгүй', expand: true, onPressed: () => _apptDetail(context, a)),
        ],
      ),
    );
  }

  Widget _smallAppt(BuildContext context, Appointment a) {
    final d = parseIso(a.date);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        onTap: () => _apptDetail(context, a),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 53,
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(color: state.colors.soft, borderRadius: BorderRadius.circular(13)),
              child: Column(
                children: [
                  Text('${d.day}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: state.colors.strong)),
                  Text('${d.month}-р сар', style: TextStyle(fontSize: 10, color: state.colors.primary)),
                ],
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  Text('${a.time} · ${a.place}', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: state.colors.strong),
          ],
        ),
      ),
    );
  }

  Widget _history(BuildContext context, List<Visit> visits) {
    if (visits.isEmpty) {
      return EmptyState(
        icon: Icons.assignment_outlined,
        title: 'Өмнөх үзлэг хараахан алга',
        desc: 'Эмч үзлэг бүртгэхэд таны цахим дэвтэрт хадгалагдана.',
        action: 'Товлосон үзлэг харах',
        onAction: () => state.setVisitSection('upcoming'),
      );
    }
    final ack = visits.where((v) => v.ack).length;
    String month = '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: Text('Миний үзлэгийн түүх', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
            BadgeChip('${visits.length} үзлэг'),
          ],
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            Expanded(child: _sum(context, 'Нийт бүртгэлтэй', '${visits.length} үзлэг')),
            const SizedBox(width: 11),
            Expanded(child: _sum(context, 'Заавартай танилцсан', '$ack / ${visits.length}')),
          ],
        ),
        const SizedBox(height: 12),
        Text('Үзлэгийн карт дээр дарахад эмчийн бичсэн зөвлөгөө, эм, шинжилгээ, дараагийн товыг дэлгэрэнгүй харна.', style: TextStyle(fontSize: 11, height: 1.65, color: Theme.of(context).hintColor)),
        const SizedBox(height: 8),
        for (final v in visits) ...[
          if (monthGroup(v.date) != month) ...[
            Padding(
              padding: const EdgeInsets.only(top: 7, bottom: 8),
              child: Text(month = monthGroup(v.date), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF928592))),
            ),
          ],
          _visitCard(context, v),
        ],
      ],
    );
  }

  Widget _sum(BuildContext context, String k, String v) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 16, 13, 16),
      decoration: BoxDecoration(color: state.colors.soft2, borderRadius: BorderRadius.circular(17), border: Border.all(color: state.colors.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
          const SizedBox(height: 8),
          Text(v, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: state.colors.strong)),
        ],
      ),
    );
  }

  Widget _visitCard(BuildContext context, Visit v) {
    final summary = (v.advice.isNotEmpty ? v.advice : (v.note.isNotEmpty ? v.note : 'Эмчийн үзлэгийн дэлгэрэнгүй тэмдэглэл энд хадгалагдана.'));
    final text = summary.length > 112 ? '${summary.substring(0, 112)}…' : summary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: AppCard(
        onTap: () => _visitDetail(context, v),
        padding: const EdgeInsets.fromLTRB(16, 17, 16, 17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                BadgeChip(niceDate(v.date)),
                const Spacer(),
                BadgeChip(v.ack ? 'Танилцсан' : 'Шинэ заавар', good: v.ack),
              ],
            ),
            const SizedBox(height: 14),
            Text(v.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.42)),
            const SizedBox(height: 7),
            Text('🩺 ${v.author.isEmpty ? 'Хяналтын эмч' : v.author}', style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
            if (v.bp.isNotEmpty || v.weight.isNotEmpty || v.fhr.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 7,
                children: [
                  if (v.bp.isNotEmpty) BadgeChip('АД ${v.bp}'),
                  if (v.weight.isNotEmpty) BadgeChip('Жин ${v.weight} кг'),
                  if (v.fhr.isNotEmpty) BadgeChip('ЗЦ ${v.fhr} /мин'),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Text(text, style: const TextStyle(fontSize: 12, height: 1.75, color: Color(0xFF776D7D))),
            const Divider(height: 28),
            Row(
              children: [
                Text('Үзлэгийн дэлгэрэнгүй →', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: state.colors.strong)),
                const Spacer(),
                if (v.advice.isNotEmpty) Icon(Icons.chat_bubble_outline, size: 14, color: state.colors.primary),
                if (v.meds.isNotEmpty || v.medicineIds.isNotEmpty) Icon(Icons.medication_outlined, size: 14, color: state.colors.primary),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _apptDetail(BuildContext context, Appointment a) {
    showEnkhekhSheet(
      context: context,
      title: 'Дараагийн үзлэг',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(a.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('${niceDate(a.date)} · ${a.time}', style: TextStyle(color: Theme.of(context).hintColor)),
          const SizedBox(height: 8),
          Text(a.place),
          const SizedBox(height: 16),
          PrimaryButton(label: 'Хаах', expand: true, onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  void _visitDetail(BuildContext context, Visit v) {
    final meds = state.patient.medsForVisit(v);
    showEnkhekhSheet(
      context: context,
      title: 'Үзлэгийн дэлгэрэнгүй',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BadgeChip(niceDate(v.date)),
          const SizedBox(height: 9),
          Text(v.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          Text(v.author.isEmpty ? 'Хянаж буй эмч' : v.author, style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            BadgeChip(v.ack ? 'Танилцсан' : 'Шинэ заавар', good: v.ack),
            if (v.bp.isNotEmpty) BadgeChip('Даралт ${v.bp}'),
            if (v.weight.isNotEmpty) BadgeChip('Жин ${v.weight} кг'),
          ]),
          const SizedBox(height: 13),
          _note('Эмчийн тэмдэглэл', v.note.isEmpty ? 'Эмч ерөнхий тэмдэглэл оруулаагүй байна.' : v.note),
          const SizedBox(height: 12),
          _note('Танд өгсөн зөвлөгөө', v.advice.isEmpty ? 'Одоогоор тусдаа зөвлөгөө бичигдээгүй байна.' : v.advice),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Эм', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                if (meds.isEmpty)
                  const Text('Энэ үзлэг дээр эм бичигдээгүй байна', style: TextStyle(fontSize: 12, color: Color(0xFF8A6E78)))
                else
                  for (final m in meds)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${m.name}${m.strength.isNotEmpty ? ' · ${m.strength}' : ''}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: state.colors.strong)),
                          if (m.dose.isNotEmpty) Text('${m.dose} · ${m.frequency} · ${m.duration}', style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
                          if (m.instructions.isNotEmpty) Text(m.instructions, style: TextStyle(fontSize: 11, height: 1.6, color: Theme.of(context).hintColor)),
                        ],
                      ),
                    ),
              ],
            ),
          ),
          if (v.tests.isNotEmpty) ...[const SizedBox(height: 12), _note('Шинжилгээ, илгээх бичиг', v.tests)],
          const SizedBox(height: 16),
          if (!v.ack)
            PrimaryButton(
              label: 'Заавартай танилцлаа',
              expand: true,
              onPressed: () async {
                final err = await state.ackVisit(v.id);
                if (!context.mounted) return;
                if (err != null) {
                  toast(context, err, error: true);
                  return;
                }
                Navigator.pop(context);
                toast(context, 'Заавартай танилцлаа.');
              },
            )
          else
            SecondaryButton(label: 'Хаах', expand: true, onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  Widget _note(String title, String body) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white, Color(0xFFFFF9FB)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: state.colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: state.colors.strong)),
          const SizedBox(height: 10),
          Text(body, style: const TextStyle(fontSize: 12, height: 1.75, color: Color(0xFF756F79))),
        ],
      ),
    );
  }

  Widget _kv(IconData i, String t, String s) {
    return Row(
      children: [
        Icon(i, size: 17, color: state.colors.primary),
        const SizedBox(width: 11),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            Text(s, style: const TextStyle(fontSize: 10, color: Color(0xFF8D8291))),
          ],
        ),
      ],
    );
  }

  String _timeLeft(Appointment a) {
    final n = daysBetweenIso(todayIso(), a.date);
    if (n == 0) return 'Өнөөдөр';
    if (n == 1) return 'Маргааш';
    return '$n хоногийн дараа';
  }
}
