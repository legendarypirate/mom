import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/content.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final w = state.gest.week.clamp(1, 41);
        final shown = filteredArticles(state.tipsCategory, adviceTrimester(w));
        return SubPage(
          title: 'Ээжийн зөвлөгөө',
          children: [
            GoodCard(
              title: 'Энэ долоо хоногт',
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  for (final (i, t) in weeklyHighlights(w).indexed) ...[
                    if (i > 0) const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.check_rounded, size: 24, color: EnkhekhColors.good),
                        const SizedBox(width: 10),
                        Expanded(child: Text(t, style: nunito(16, 24, 700, EnkhekhColors.goodBody))),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Categories(state: state),
            const SizedBox(height: 16),
            if (shown.isNotEmpty) ...[
              RowsCard(rows: [for (final a in shown) _ArticleRow(article: a)]),
              const SizedBox(height: 16),
            ],
            AppCard(
              color: EnkhekhColors.dangerBg,
              borderColor: EnkhekhColors.dangerBorder,
              padding: EdgeInsets.zero,
              child: ActionRow(
                icon: Icons.warning_amber_rounded,
                label: 'Аюулын шинж',
                color: EnkhekhColors.dangerText,
                minHeight: 58,
                onTap: () => showDangerSheet(context),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Мэдээлэл: ДЭМБ · ACOG · NHS · CDC. Эдгээр нь ерөнхий зөвлөгөө бөгөөд эмчийн хувийн зааврыг орлохгүй.',
              style: nunito(14, 21, 600, EnkhekhColors.sub),
            ),
          ],
        );
      },
    );
  }
}

/// Chips that scroll sideways to both edges of the screen.
class _Categories extends StatelessWidget {
  const _Categories({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: math.max(48, MediaQuery.textScalerOf(context).scale(15) * 1.4 + 18),
      child: OverflowBox(
        minWidth: width,
        maxWidth: width,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              for (final (i, (id, label)) in adviceCategories.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Pill(label: label, selected: state.tipsCategory == id, onTap: () => state.setTipsCategory(id)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleRow extends StatelessWidget {
  const _ArticleRow({required this.article});
  final AdviceArticle article;

  @override
  Widget build(BuildContext context) {
    final a = article;
    final icon = switch (a.icon) {
      'sun' => Icons.wb_sunny_outlined,
      'shield' => Icons.shield_outlined,
      'book' => Icons.auto_stories_outlined,
      'activity' => Icons.directions_walk_rounded,
      'baby' => Icons.child_care_rounded,
      'calendar' => Icons.calendar_today_outlined,
      'clipboard' => Icons.assignment_outlined,
      'alert' => Icons.warning_amber_rounded,
      _ => Icons.favorite_border_rounded,
    };
    final (color, bg) = switch (a.color) {
      'lavender' => (EnkhekhColors.lavender, EnkhekhColors.lavenderBg),
      'mint' => (EnkhekhColors.good, EnkhekhColors.mintBg),
      'sky' => (EnkhekhColors.sky, EnkhekhColors.skyBg),
      'rose' => (EnkhekhColors.dangerText, EnkhekhColors.dangerBg),
      _ => (EnkhekhColors.peach, EnkhekhColors.peachBg),
    };
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => showArticleSheet(context, a),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              IconTile(icon: icon, color: color, bg: bg),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.title, style: nunito(17, 26, 800)),
                    Text(a.desc, style: nunito(15, 22, 600, EnkhekhColors.sub)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, size: 26, color: context.colors.strong),
            ],
          ),
        ),
      ),
    );
  }
}
