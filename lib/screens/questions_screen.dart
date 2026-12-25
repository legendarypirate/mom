import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class QuestionsScreen extends StatelessWidget {
  const QuestionsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final rows = [...state.patient.questions]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Scaffold(
      backgroundColor: state.colors.bg,
      appBar: AppBar(title: const Text('Миний асуултууд', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.white, state.colors.soft]),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: const Color(0xFFF0E0E8)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('ЭНХЭХ · ЭМЧТЭЙ ХОЛБОГДОХ'),
                const SizedBox(height: 5),
                const Text('Миний асуултууд ♡', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('${state.patient.clinic} · Асуулт илгээж, эмчийн хариуг эндээс уншаарай.', style: TextStyle(fontSize: 12, height: 1.7, color: Theme.of(context).hintColor)),
                const SizedBox(height: 15),
                PrimaryButton(label: '＋ Шинэ асуулт', onPressed: () => showAskSheet(context, state)),
              ],
            ),
          ),
          const SizedBox(height: 15),
          if (rows.isEmpty)
            const EmptyState(icon: Icons.chat_bubble_outline, title: 'Асуулт алга', desc: 'Эмчээсээ асуух зүйлээ бичээрэй. Хариу энд харагдана.')
          else
            for (final q in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: AppCard(
                  onTap: () {
                    state.markQuestionSeen(q.id);
                    _thread(context, q);
                  },
                  padding: const EdgeInsets.all(16),
                  color: q.status == 'answered' && (q.seenAt == null || q.seenAt!.isEmpty) ? const Color(0xFFFFF9FC) : Colors.white,
                  borderColor: q.status == 'answered' && (q.seenAt == null || q.seenAt!.isEmpty) ? const Color(0xFFEEBED4) : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(q.category, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB86489))),
                          const Spacer(),
                          Text(q.createdAt.split('T').first, style: const TextStyle(fontSize: 10, color: Color(0xFF9B90A0))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(q.text.length > 110 ? '${q.text.substring(0, 110)}…' : q.text, style: const TextStyle(fontSize: 13, height: 1.55, fontWeight: FontWeight.w700, color: Color(0xFF302A37))),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          BadgeChip(
                            q.status == 'answered' ? 'Хариулсан' : 'Хүлээгдэж байна',
                            good: q.status == 'answered',
                          ),
                          const Spacer(),
                          const Icon(Icons.chevron_right, size: 18),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    ),
    );
  }

  void _thread(BuildContext context, Question q) {
    showEnkhekhSheet(
      context: context,
      title: 'Миний асуулт',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q.category, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF8C8496))),
          const SizedBox(height: 7),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: const Color(0xFFF5F5F8), borderRadius: BorderRadius.circular(17)),
            child: Text(q.text, style: const TextStyle(fontSize: 13, height: 1.75, color: Color(0xFF494451))),
          ),
          if (q.status == 'answered') ...[
            const SizedBox(height: 13),
            Text(q.repliedBy.isEmpty ? 'Хорооны эмч' : q.repliedBy, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF8C8496))),
            const SizedBox(height: 7),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: const Color(0xFFEDF9F4), borderRadius: BorderRadius.circular(17)),
              child: Text(q.reply, style: const TextStyle(fontSize: 13, height: 1.75, color: Color(0xFF226D5F))),
            ),
          ] else ...[
            const SizedBox(height: 18),
            const SoftCallout('Таны асуулт хорооны эмчид илгээгдсэн. Хариу ирэхэд “Миний асуултууд” хэсэгт харагдана.'),
          ],
          const SizedBox(height: 17),
          SecondaryButton(label: '← Асуултууд руу буцах', expand: true, onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}
