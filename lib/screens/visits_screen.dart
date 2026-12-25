import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class VisitsScreen extends StatelessWidget {
  const VisitsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return TabPage(
      onRefresh: state.refreshPatient,
      children: [
        const PageTitle('Үзлэг'),
        SegmentedTabs(
          items: const [('upcoming', 'Удахгүй'), ('history', 'Өмнөх')],
          value: state.visitSection,
          onChanged: state.setVisitSection,
          fontSize: 15,
        ),
        const SizedBox(height: 16),
        ...state.visitSection == 'history' ? _history(context) : _upcoming(context),
      ],
    );
  }

  List<Widget> _upcoming(BuildContext context) {
    final p = state.patient;
    final nearest = p.latestAppointment();
    final others = p.appointments
        .where((a) => a.status == 'planned' && a.date.compareTo(todayIso()) >= 0 && !identical(a, nearest))
        .toList()
      ..sort((a, b) => '${a.date} ${a.time}'.compareTo('${b.date} ${b.time}'));

    return [
      if (nearest == null)
        const EmptyState(
          icon: Icons.calendar_today_outlined,
          title: 'Удахгүй болох үзлэг алга',
          desc: 'Таны хяналтын эмч шинэ үзлэг товлоход энд автоматаар харагдана.',
        )
      else
        _NearestCard(appointment: nearest),
      for (final a in others) ...[const SizedBox(height: 12), _OtherCard(appointment: a)],
      const SizedBox(height: 16),
      _CalendarCard(state: state),
      if (p.tasks.isNotEmpty) ...[
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Үзлэгтээ бэлдэх', style: nunito(19, 28, 800)),
              const SizedBox(height: 10),
              CheckList(
                onToggle: state.toggleTask,
                items: [for (final t in p.tasks) (id: t.id, label: t.label, note: null, checked: t.done)],
              ),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _history(BuildContext context) {
    final visits = [...state.patient.visits]..sort((a, b) => b.date.compareTo(a.date));
    if (visits.isEmpty) {
      return const [
        EmptyState(
          icon: Icons.assignment_outlined,
          title: 'Өмнөх үзлэг хараахан алга',
          desc: 'Эмч үзлэг бүртгэхэд таны цахим дэвтэрт хадгалагдана.',
        ),
      ];
    }
    return [
      for (final (i, v) in visits.indexed) ...[
        if (i > 0) const SizedBox(height: 16),
        _PastCard(visit: v, onTap: () => showVisitSheet(context, state, v)),
      ],
    ];
  }
}

String _time(Appointment a) => a.time.isEmpty ? 'Цаг тодорхойгүй' : '${a.time} цагт';
String _place(Appointment a) => a.place.isEmpty ? 'Байршил тодорхойгүй' : a.place;

class _NearestCard extends StatelessWidget {
  const _NearestCard({required this.appointment});
  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final c = context.colors;
    final d = parseIso(a.date);
    Widget line(IconData icon, String text) => Row(
          children: [
            Icon(icon, size: 22, color: c.strong),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: nunito(16, 24, 700))),
          ],
        );
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              DateTile(day: d.day, month: d.month, width: 74, daySize: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(daysLeft(a.date), style: nunito(15, 22, 800, c.strong)),
                    const SizedBox(height: 2),
                    Text(a.title, style: nunito(17, 26, 800)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          line(Icons.schedule_rounded, _time(a)),
          const SizedBox(height: 10),
          line(Icons.location_on_outlined, _place(a)),
        ],
      ),
    );
  }
}

class _OtherCard extends StatelessWidget {
  const _OtherCard({required this.appointment});
  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(shortDate(a.date), style: nunito(15, 22, 800, context.colors.strong)),
          Text(a.title, style: nunito(16, 24, 800)),
          Text('${_time(a)} · ${_place(a)}', style: nunito(15, 22, 600, EnkhekhColors.sub)),
        ],
      ),
    );
  }
}

class _PastCard extends StatelessWidget {
  const _PastCard({required this.visit, required this.onTap});
  final Visit visit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v = visit;
    final c = context.colors;
    final summary = v.advice.isNotEmpty ? v.advice : v.note;
    return Semantics(
      button: true,
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(niceDate(v.date), style: nunito(15, 22, 700, EnkhekhColors.sub))),
                const SizedBox(width: 10),
                BadgeChip(v.ack ? 'Танилцсан' : 'Шинэ заавар', good: v.ack),
              ],
            ),
            const SizedBox(height: 8),
            Text(v.title, style: nunito(18, 27, 800)),
            if (summary.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: nunito(16, 24, 600, EnkhekhColors.body)),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Flexible(child: Text('Дэлгэрэнгүй', style: nunito(16, 24, 800, c.strong))),
                const SizedBox(width: 2),
                Icon(Icons.chevron_right_rounded, size: 24, color: c.strong),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Calendar

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({required this.state});
  final AppState state;

  static const _weekdays = ['Да', 'Мя', 'Лх', 'Пү', 'Ба', 'Бя', 'Ня'];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = state.patient;
    final month = state.calMonth;
    final visitDays = {
      for (final a in p.appointments)
        if (a.status != 'cancelled') a.date,
      for (final v in p.visits) v.date,
    };
    final journalDays = {
      for (final m in p.measurements) m.date,
      for (final s in p.symptoms) s.date,
      for (final k in p.kicks) k.date,
    };
    final due = p.dueDate();

    final blanks = DateTime(month.year, month.month).weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final rows = ((blanks + days) / 7).ceil();

    Widget day(int n) {
      final iso = isoDate(DateTime(month.year, month.month, n));
      final marks = [
        if (visitDays.contains(iso)) ('Үзлэг', c.fill),
        if (journalDays.contains(iso)) ('Тэмдэглэл', EnkhekhColors.good),
        if (iso == due) ('Төрөх өдөр', EnkhekhColors.dueDot),
      ];
      final selected = iso == state.calDate;
      return Semantics(
        button: true,
        selected: selected,
        label: [monthDay(iso), for (final m in marks) m.$1].join(', '),
        excludeSemantics: true,
        onTap: () => state.setCalDate(iso),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: () => state.setCalDate(iso),
          child: SizedBox(
            height: 50,
            child: Column(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? c.fill : null,
                    borderRadius: BorderRadius.circular(13),
                    border: iso == todayIso() ? Border.all(color: c.fill, width: 2) : null,
                  ),
                  child: Text('$n', style: nunito(16, 22, 700, selected ? EnkhekhColors.paper : EnkhekhColors.ink)),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final (i, m) in marks.indexed) ...[if (i > 0) const SizedBox(width: 3), _Dot(color: m.$2, size: 6)],
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  hint: 'Өнөөдөр рүү буцах',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      state.setCalMonth(DateTime.now());
                      state.setCalDate(todayIso());
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        heightFactor: 1,
                        child: Text(monthGroup(isoDate(month)), style: nunito(18, 27, 800)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              for (final (icon, label, step) in const [
                (Icons.chevron_left_rounded, 'Өмнөх сар', -1),
                (Icons.chevron_right_rounded, 'Дараагийн сар', 1),
              ]) ...[
                if (step > 0) const SizedBox(width: 8),
                SquareIconButton(
                  icon: icon,
                  label: label,
                  size: 44,
                  radius: 14,
                  iconSize: 26,
                  onTap: () => state.setCalMonth(DateTime(month.year, month.month + step)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final d in _weekdays)
                Expanded(child: Text(d, textAlign: TextAlign.center, style: nunito(14, 21, 700, EnkhekhColors.sub))),
            ],
          ),
          for (var r = 0; r < rows; r++) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: switch (r * 7 + col - blanks + 1) {
                      final n when n >= 1 && n <= days => day(n),
                      _ => const SizedBox(height: 50),
                    },
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final (label, color) in [
                ('Үзлэг', c.fill),
                ('Тэмдэглэл', EnkhekhColors.good),
                ('Төрөх өдөр', EnkhekhColors.dueDot),
              ])
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Dot(color: color, size: 9),
                    const SizedBox(width: 6),
                    Text(label, style: nunito(14, 21, 600, EnkhekhColors.sub)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, thickness: 1, color: c.line),
          const SizedBox(height: 14),
          Text(shortDate(state.calDate), style: nunito(16, 24, 800)),
          ..._dayItems(context),
        ],
      ),
    );
  }

  List<Widget> _dayItems(BuildContext context) {
    final p = state.patient;
    final date = state.calDate;
    Widget text(String t) => Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(t, style: nunito(16, 24, 600, EnkhekhColors.body)),
        );

    final items = <Widget>[
      for (final a in p.appointments)
        if (a.date == date && a.status != 'cancelled')
          text([a.title, if (a.time.isNotEmpty) a.time, if (a.place.isNotEmpty) a.place].join(' · ')),
      for (final v in p.visits)
        if (v.date == date)
          LinkButton(label: v.title, align: Alignment.centerLeft, onPressed: () => showVisitSheet(context, state, v)),
      for (final m in p.measurements)
        if (m.date == date)
          text([
            if (m.bp.isNotEmpty) 'Даралт ${m.bp}',
            if (m.weight.isNotEmpty) 'Жин ${m.weight} кг',
            if (m.note.isNotEmpty) m.note,
          ].join(' · ')),
      for (final s in p.symptoms)
        if (s.date == date) text(['Мэдрэмж', s.mood, if (s.note.isNotEmpty) s.note].join(' · ')),
      for (final k in p.kicks)
        if (k.date == date) text(['Хөдөлгөөн', k.time, '${k.count} удаа', if (k.note.isNotEmpty) k.note].join(' · ')),
      if (p.dueDate() == date) ...[
        text('Тооцоолсон төрөх өдөр'),
        Text('Ойролцоолол. Эмчийн бодит төлөвлөгөө давуу.', style: nunito(14, 21, 600, EnkhekhColors.sub)),
      ],
    ];
    return items.isEmpty ? [text('Энэ өдөр товлолт, тэмдэглэл алга.')] : items;
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}
