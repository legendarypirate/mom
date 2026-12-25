import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = state.patient;
    final ms = [...p.measurements].reversed.toList();
    final sy = [...p.symptoms].reversed.toList();
    final ks = [...p.kicks].reversed.toList();

    return ListView(
      primary: false,
      padding: tabListPadding(context),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(19, 18, 19, 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [state.colors.soft, Colors.white]),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: state.colors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.favorite, color: state.colors.strong, size: 18),
                  const SizedBox(width: 9),
                  Text('Миний өдрийн тэмдэглэл', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: state.colors.strong)),
                ],
              ),
              const SizedBox(height: 9),
              Text('Даралт, жин, мэдрэмж, ургийн хөдөлгөөнөө энд хадгална. Энэ нь эмчийн бүртгэлийг орлохгүй.', style: TextStyle(fontSize: 12, height: 1.75, color: Theme.of(context).hintColor)),
            ],
          ),
        ),
        const SizedBox(height: 19),
        _panel(
          context,
          icon: Icons.show_chart,
          title: 'Даралт, жин',
          subtitle: 'Өөрийн хэмжилт',
          count: ms.length,
          action: 'Нэмэх',
          onAdd: () => showBpSheet(context, state),
          empty: 'Хэмжилт хараахан алга.',
          children: [
            for (final m in ms)
              _entry(
                context,
                Icons.show_chart,
                niceDate(m.date),
                m.note.isEmpty ? 'Өөрийн оруулсан хэмжилтийн тэмдэглэл' : m.note,
                [
                  if (m.bp.isNotEmpty) '${m.bp}\nмм.муб',
                  if (m.weight.isNotEmpty) '${m.weight} кг',
                ].join('\n'),
              ),
          ],
        ),
        const SizedBox(height: 15),
        _panel(
          context,
          icon: Icons.favorite,
          title: 'Миний мэдрэмж',
          subtitle: 'Өдөр тутмын тэмдэглэл',
          count: sy.length,
          action: 'Нэмэх',
          onAdd: () => showMoodSheet(context, state),
          empty: 'Мэдрэмжийн тэмдэглэл алга.',
          children: [
            for (final s in sy) _entry(context, Icons.favorite, s.mood, '${niceDate(s.date)} · ${s.note.isEmpty ? 'Нэмэлт тэмдэглэлгүй' : s.note}', 'Мэдрэмж'),
          ],
        ),
        const SizedBox(height: 15),
        _panel(
          context,
          icon: Icons.child_care,
          title: 'Ургийн хөдөлгөөн',
          subtitle: 'Өөрийн ажиглалт',
          count: ks.length,
          action: 'Нэмэх',
          onAdd: () => showKickSheet(context, state),
          empty: 'Хөдөлгөөний тэмдэглэл алга.',
          children: [
            for (final k in ks) _entry(context, Icons.child_care, '${niceDate(k.date)} · ${k.time}', k.note.isEmpty ? 'Ургийн хөдөлгөөний хувийн тэмдэглэл' : k.note, '${k.count}\nудаа'),
          ],
        ),
        const SizedBox(height: 15),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFFFFF8FB), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF1DDE6))),
          child: const Text('Хөдөлгөөн багасах, цус гарах, хүчтэй өвдөх үед тэмдэглэл бичиж хүлээхгүй. Шууд эмнэлэгт хандана уу.', style: TextStyle(fontSize: 11, height: 1.7, color: Color(0xFF8C6C77))),
        ),
      ],
    );
  }

  Widget _panel(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required int count,
    required String action,
    required VoidCallback onAdd,
    required String empty,
    required List<Widget> children,
  }) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBox(icon: icon, size: 42),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                    Text(subtitle, style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
                  ],
                ),
              ),
              SecondaryButton(label: action, expand: false, onPressed: onAdd, icon: Icons.add),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 53, top: 8, bottom: 13),
            child: Text('$count бүртгэл', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
          ),
          if (children.isEmpty)
            Text(empty, style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor))
          else
            ...children,
        ],
      ),
    );
  }

  Widget _entry(BuildContext context, IconData icon, String title, String sub, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white, Color(0xFFFFFCFD)]),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: state.colors.line),
      ),
      child: Row(
        children: [
          IconBox(icon: icon, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: state.colors.strong)),
                const SizedBox(height: 5),
                Text(sub, style: TextStyle(fontSize: 11, height: 1.65, color: Theme.of(context).hintColor)),
              ],
            ),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 78),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: const Color(0xFFFAF6F8), borderRadius: BorderRadius.circular(14), border: Border.all(color: state.colors.line)),
            child: Text(value, textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: state.colors.strong)),
          ),
        ],
      ),
    );
  }
}
