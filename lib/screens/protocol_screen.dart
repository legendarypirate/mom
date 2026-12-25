import 'package:flutter/material.dart';

import '../data/content.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../widgets/common.dart';

const protocolNote =
    'Энэ checklist нь эхийн өөрийн тэмдэглэл. Эмчийн баталгаажуулалт биш. Жинхэнэ үзлэгийн дүнг “Миний үзлэг” хэсгээс харна уу.';

bool _isDone(AppState state, int stepIndex, ProtocolTask t) => state.patient.protocolTasks['$stepIndex:${t.id}'] == 'reported';

/// The tasks of one visit as checkboxes.
class ProtocolTasks extends StatelessWidget {
  const ProtocolTasks({super.key, required this.state, required this.stepIndex, required this.tasks});
  final AppState state;
  final int stepIndex;
  final List<ProtocolTask> tasks;

  Future<String?> _toggle(String id) async {
    // Saving reloads the patient, which moves the tracker to today's week.
    final week = state.previewWeek;
    final err = await state.toggleProtocolTask(stepIndex, id);
    if (state.loggedIn && state.previewWeek != week) state.setPreviewWeek(week);
    return err;
  }

  @override
  Widget build(BuildContext context) => CheckList(
        onToggle: _toggle,
        items: [
          for (final t in tasks)
            (id: t.id, label: t.label, note: t.requiredTask ? null : 'Эмчийн заалтаар', checked: _isDone(state, stepIndex, t)),
        ],
      );
}

class ProtocolScreen extends StatelessWidget {
  const ProtocolScreen({super.key, required this.state, required this.stepIndex});
  final AppState state;
  final int stepIndex;

  @override
  Widget build(BuildContext context) {
    final step = protocolSteps[stepIndex];
    final exams = step.tasks.where((t) => t.group == 'exam').toList();
    final labs = step.tasks.where((t) => t.group == 'lab').toList();
    final required = step.tasks.where((t) => t.requiredTask).toList();

    Widget list(String title, List<ProtocolTask> tasks) => Padding(
          padding: const EdgeInsets.only(top: 16),
          child: AppCard(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: nunito(19, 28, 800)),
                const SizedBox(height: 10),
                ProtocolTasks(state: state, stepIndex: stepIndex, tasks: tasks),
              ],
            ),
          ),
        );

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final done = required.where((t) => _isDone(state, stepIndex, t)).length;
        return SubPage(
          title: '${step.index + 1}-р үзлэг',
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.period, style: nunito(15, 22, 800, context.colors.strong)),
                  Text(step.title, style: nunito(20, 27, 800)),
                  const SizedBox(height: 14),
                  ProgressBar(pct: required.isEmpty ? 0 : done / required.length * 100),
                  const SizedBox(height: 8),
                  Text('$done / ${required.length} бэлэн', style: nunito(15, 22, 700)),
                ],
              ),
            ),
            if (exams.isNotEmpty) list('Үзлэг', exams),
            if (labs.isNotEmpty) list('Шинжилгээ', labs),
            const SizedBox(height: 16),
            ExpandCard(
              title: 'Эмчийн өгөх зөвлөгөө',
              minHeight: 60,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < step.advice.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      NumberedPoint(number: i + 1, text: step.advice[i]),
                    ],
                    const SizedBox(height: 14),
                    Text('Эх сурвалж: ${step.source}', style: nunito(14, 21, 600, context.colors.sub)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(protocolNote, style: nunito(14, 21, 600, context.colors.sub)),
          ],
        );
      },
    );
  }
}
