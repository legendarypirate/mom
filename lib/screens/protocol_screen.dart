import 'package:flutter/material.dart';

import '../data/content.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class ProtocolScreen extends StatelessWidget {
  const ProtocolScreen({super.key, required this.state, required this.stepIndex});
  final AppState state;
  final int stepIndex;

  @override
  Widget build(BuildContext context) {
    final step = protocolSteps[stepIndex];
    final exams = step.tasks.where((t) => t.group == 'exam').toList();
    final labs = step.tasks.where((t) => t.group == 'lab').toList();
    final required = step.tasks.where((t) => t.requiredTask).length;
    final done = step.tasks.where((t) => state.patient.protocolTasks['$stepIndex:${t.id}'] == 'reported').length;
    final pct = required == 0 ? 0 : (done / required * 100).round();

    Widget list(String title, List<ProtocolTask> tasks) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
                BadgeChip('${tasks.length}'),
              ],
            ),
            for (final t in tasks)
              Builder(builder: (_) {
                final key = '$stepIndex:${t.id}';
                final reported = state.patient.protocolTasks[key] == 'reported';
                return InkWell(
                  onTap: () async {
                    final err = await state.toggleProtocolTask(stepIndex, t.id);
                    if (context.mounted && err != null) toast(context, err, error: true);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(top: 9),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: reported ? state.colors.soft2 : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: reported ? state.colors.accent : state.colors.line),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 27,
                          height: 27,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: reported ? state.colors.accent : Colors.white,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: reported ? state.colors.accent : const Color(0xFFCBBDC8), width: 1.8),
                          ),
                          child: reported ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: state.colors.strong)),
                              Text(t.requiredTask ? 'Журмын үндсэн үзлэг' : 'Эмчийн заалтаар', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
                            ],
                          ),
                        ),
                        if (!t.requiredTask)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            decoration: BoxDecoration(color: const Color(0xFFFFF4E7), borderRadius: BorderRadius.circular(10)),
                            child: const Text('Сонголттой', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFFA77332))),
                          ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      );
    }

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Scaffold(
      backgroundColor: state.colors.bg,
      appBar: AppBar(title: Text('№${step.index + 1} үзлэг', style: const TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [state.colors.soft, Colors.white]),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: const Color(0xFFEFD9E3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('ЖУРМЫН ХЯНАЛТ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: state.colors.accent)),
                    const Spacer(),
                    BadgeChip(step.period),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 51,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFF3DDE5))),
                      child: Text('${step.index + 1}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: state.colors.accent)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step.period, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: state.colors.accent)),
                          Text(step.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: state.colors.strong, height: 1.25)),
                          Text('Эх сурвалж: ${step.source}', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: state.colors.line)),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text('Өөрийн checklist', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                          const Spacer(),
                          Text('$pct%', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: state.colors.accent)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ProgressBar(pct: pct.toDouble()),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text('$done / $required үндсэн', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
                          const Spacer(),
                          Text('Өөрөө тэмдэглэнэ', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (exams.isNotEmpty) list('Үзлэг', exams),
          if (labs.isNotEmpty) ...[const SizedBox(height: 12), list('Шинжилгээ', labs)],
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Энэ үзлэгт өгөх зөвлөгөө', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                for (var i = 0; i < step.advice.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                          decoration: BoxDecoration(color: state.colors.soft, borderRadius: BorderRadius.circular(11)),
                          child: Text('${i + 1}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: state.colors.accent)),
                        ),
                        const SizedBox(width: 11),
                        Expanded(child: Text(step.advice[i], style: const TextStyle(fontSize: 12, height: 1.65))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SoftCallout('Энэ checklist нь эхийн өөрийн тэмдэглэл. Эмчийн баталгаажуулалт биш. Жинхэнэ үзлэгийн дүнг “Миний үзлэг” хэсгээс харна уу.'),
        ],
      ),
    ),
    );
  }
}
