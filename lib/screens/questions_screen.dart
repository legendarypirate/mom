import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class QuestionsScreen extends StatelessWidget {
  const QuestionsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final rows = [...state.patient.questions]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return SubPage(
          title: 'Эмчээс асуух',
          children: [
            PrimaryButton(label: 'Асуулт бичих', icon: Icons.add_rounded, onPressed: () => showAskSheet(context, state)),
            const SizedBox(height: 16),
            if (rows.isEmpty)
              const EmptyState(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'Асуулт алга',
                desc: 'Эмчээсээ асуух зүйлээ бичээрэй. Хариу энд харагдана.',
              )
            else ...[
              Semantics(header: true, child: Text('Миний асуултууд', style: nunito(19, 28, 800))),
              for (final q in rows) ...[
                const SizedBox(height: 16),
                _QuestionCard(
                  question: q,
                  onTap: () {
                    state.markQuestionSeen(q.id);
                    showQuestionSheet(context, q);
                  },
                ),
              ],
            ],
            const SizedBox(height: 16),
            Text(notUrgentNote, style: nunito(14, 21, 600, context.colors.sub)),
          ],
        );
      },
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.question, required this.onTap});
  final Question question;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final q = question;
    final answered = q.status == 'answered';
    final unread = answered && (q.seenAt == null || q.seenAt!.isEmpty);
    return Semantics(
      button: true,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(shortDate(isoDay(q.createdAt)), style: nunito(15, 22, 700, context.colors.sub))),
                const SizedBox(width: 10),
                BadgeChip(
                  unread ? 'Шинэ хариу' : (answered ? 'Хариулсан' : 'Хүлээж байна'),
                  good: answered && !unread,
                  alert: !answered,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(q.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: nunito(17, 26, 700)),
          ],
        ),
      ),
    );
  }
}
