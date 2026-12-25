import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _refreshing = true);
    final err = await guarded(widget.state.refreshPatient);
    if (mounted) setState(() => _refreshing = false);
    toastOn(messenger, err ?? 'Мэдээлэл шинэчлэгдлээ.', error: err != null);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final c = context.colors;
    final p = state.patient;
    final g = state.gest;
    final name = p.name.trim();
    final rows = [
      ('Эмнэлэг', p.clinic),
      ('Эмч', p.doctor),
      ('Хугацаа', '${g.week} долоо хоног ${g.day} өдөр'),
      ('Төрөх өдөр', niceDate(p.dueDate())),
      ('Сүүлийн сарын тэмдэг', p.lmp.isEmpty ? '' : niceDate(p.lmp)),
      ('Нэвтрэх утас', p.phone),
    ].where((r) => r.$2.trim().isNotEmpty);

    return TabPage(
      children: [
        const PageTitle('Профайл'),
        Row(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: EnkhekhColors.paper,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: c.line),
              ),
              child: name.isEmpty
                  ? Icon(Icons.person_outline_rounded, size: 30, color: c.tileText)
                  : ExcludeSemantics(child: Text(name.characters.first.toUpperCase(), style: nunito(24, 32, 800, c.tileText))),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (name.isNotEmpty) Text(name, style: nunito(20, 27, 800)),
                  Text('Дэвтрийн дугаар: ${p.id}', style: nunito(15, 22, 600, EnkhekhColors.sub)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        RowsCard(rows: [for (final (label, value) in rows) InfoRow(label: label, value: value)]),
        const SizedBox(height: 16),
        Text('Энэ мэдээллийг зөвхөн хорооны эмч засна.', style: nunito(14, 21, 600, EnkhekhColors.sub)),
        const SizedBox(height: 16),
        RowsCard(
          rows: [
            ActionRow(
              icon: Icons.favorite_border_rounded,
              label: 'Хүүхдийн хүйс',
              fontSize: 16,
              minHeight: 60,
              trailing: Text(genderLabel(p.gender), style: nunito(16, 24, 700, EnkhekhColors.sub)),
              onTap: () => showProfileSheet(context, state),
            ),
            ActionRow(
              icon: Icons.refresh_rounded,
              label: 'Мэдээлэл шинэчлэх',
              fontSize: 16,
              minHeight: 60,
              arrow: false,
              trailing: _refreshing
                  ? SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.6, color: c.fill))
                  : null,
              onTap: _refreshing ? null : _refresh,
            ),
            ActionRow(
              icon: Icons.logout_rounded,
              label: 'Гарах',
              fontSize: 16,
              minHeight: 60,
              arrow: false,
              color: EnkhekhColors.dangerText,
              onTap: () => showLogoutSheet(context, state),
            ),
          ],
        ),
      ],
    );
  }
}
