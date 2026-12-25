import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, required this.state});
  final AppState state;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  String _view = 'bp';

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final p = state.patient;
    final (addLabel, onAdd, empty, rows) = switch (_view) {
      'mood' => (
          'Мэдрэмж нэмэх',
          () => showMoodSheet(context, state),
          'Мэдрэмжийн тэмдэглэл алга.',
          [
            for (final s in _newestFirst(p.symptoms, (s) => s.date))
              _Entry(title: moodLabel(s.mood), date: shortDate(s.date), note: s.note),
          ],
        ),
      'kick' => (
          'Хөдөлгөөн нэмэх',
          () => showKickSheet(context, state),
          'Хөдөлгөөний тэмдэглэл алга.',
          [
            for (final k in _newestFirst(p.kicks, (k) => '${k.date} ${k.time}'))
              _Entry(
                title: [shortDate(k.date), if (k.time.isNotEmpty) k.time].join(' · '),
                note: k.note,
                value: '${k.count} удаа',
              ),
          ],
        ),
      _ => (
          'Даралт, жин нэмэх',
          () => showBpSheet(context, state),
          'Хэмжилт хараахан алга.',
          [
            for (final m in _newestFirst(p.measurements, (m) => m.date))
              _Entry(
                title: shortDate(m.date),
                note: m.note,
                value: m.bp.isNotEmpty ? m.bp : '${m.weight} кг',
                subValue: m.bp.isNotEmpty && m.weight.isNotEmpty ? '${m.weight} кг' : '',
              ),
          ],
        ),
    };

    return TabPage(
      onRefresh: state.refreshPatient,
      children: [
        const PageTitle('Тэмдэглэл'),
        SegmentedTabs(
          items: const [('bp', 'Даралт, жин'), ('mood', 'Мэдрэмж'), ('kick', 'Хөдөлгөөн')],
          value: _view,
          onChanged: (v) => setState(() => _view = v),
          fontSize: 15,
        ),
        const SizedBox(height: 16),
        PrimaryButton(label: addLabel, icon: Icons.add_rounded, onPressed: onAdd),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          AppCard(child: Text(empty, textAlign: TextAlign.center, style: nunito(16, 24, 600, context.colors.sub)))
        else
          RowsCard(rows: rows),
        const SizedBox(height: 16),
        const WarningCallout('Хөдөлгөөн багасах, цус гарах, хүчтэй өвдөх үед тэмдэглэл бичиж хүлээхгүй. Шууд эмнэлэгт хандана уу.'),
      ],
    );
  }
}

/// By date, and what was added last comes first on the same date.
List<T> _newestFirst<T>(List<T> items, String Function(T) key) {
  final sorted = items.indexed.toList()
    ..sort((a, b) {
      final byKey = key(b.$2).compareTo(key(a.$2));
      return byKey != 0 ? byKey : b.$1.compareTo(a.$1);
    });
  return [for (final (_, item) in sorted) item];
}

class _Entry extends StatelessWidget {
  const _Entry({required this.title, this.date = '', this.note = '', this.value = '', this.subValue = ''});
  final String title;
  final String date;
  final String note;
  final String value;
  final String subValue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: nunito(16, 24, 800)),
                if (date.isNotEmpty) Text(date, style: nunito(15, 22, 600, context.colors.sub)),
                if (note.isNotEmpty) Text(note, style: nunito(15, 22, 600, context.colors.sub)),
              ],
            ),
          ),
          if (value.isNotEmpty) ...[
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(value, style: nunito(18, 27, 800, context.colors.strong)),
                if (subValue.isNotEmpty) Text(subValue, style: nunito(15, 22, 700, context.colors.sub)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
