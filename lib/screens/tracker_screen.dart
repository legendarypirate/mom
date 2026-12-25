import 'package:flutter/material.dart';

import '../data/content.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';
import '../widgets/baby_growth.dart';
import '../widgets/common.dart';
import 'protocol_screen.dart';
import 'sheets.dart';

class TrackerScreen extends StatelessWidget {
  const TrackerScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final w = state.previewWeek;
    final view = state.trackView;
    final info = weekInfoFor(w);

    return TabPage(
      topOffset: -12, // The tap area of the week title starts above its text.
      children: [
        _WeekHeader(state: state),
        SegmentedTabs(
          items: const [('baby', 'Хүүхэд'), ('body', 'Ээж'), ('plan', 'Бэлтгэл')],
          value: view,
          onChanged: state.setTrackView,
        ),
        const SizedBox(height: 16),
        if (view == 'plan')
          _PlanCard(state: state)
        else ...[
          if (view == 'baby') _BabyCard(state: state, info: info) else _MomCard(info: info),
          const SizedBox(height: 16),
          ExpandCard(
            key: ValueKey('details-$view'),
            title: 'Дэлгэрэнгүй',
            accent: true,
            child: _Bullets(items: view == 'baby' ? babyBullets(w) : momBullets(w), note: view == 'baby' ? null : _momSafety),
          ),
          const SizedBox(height: 16),
          GoodCard(title: 'Энэ долоо хоногт', child: Text(info.action, style: nunito(16, 25, 600, EnkhekhColors.goodBody))),
        ],
        const SizedBox(height: 16),
        _SafetyCard(week: w),
        const SizedBox(height: 16),
        ExpandCard(title: '8 үзлэгийн хуваарь', child: _VisitPlan(state: state)),
      ],
    );
  }
}

const _momSafety =
    'Шинж тэмдэг хүн бүрд өөр байж болно. Огцом өвдөлт, цус алдалт, шингэн гоожих, ухаан балартах зэрэг тохиолдолд товоо хүлээлгүй эмчид хандана уу.';

class _WeekHeader extends StatelessWidget {
  const _WeekHeader({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final w = state.previewWeek;
    final current = state.gest.week.clamp(1, 41);
    final isCurrent = w == current;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: SquareIconButton(
            icon: Icons.chevron_left_rounded,
            label: 'Өмнөх долоо хоног',
            onTap: w <= 1 ? null : () => state.setPreviewWeek(w - 1),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              Semantics(
                button: true,
                hint: 'Долоо хоног сонгох',
                child: InkWell(
                  onTap: () => _showWeekPicker(context, state),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(4, 12, 4, isCurrent ? 0 : 6),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(child: Text('$w-р долоо хоног', textAlign: TextAlign.center, style: nunito(22, 30, 800))),
                            Icon(Icons.keyboard_arrow_down_rounded, size: 24, color: c.ink),
                          ],
                        ),
                        if (isCurrent) ...[
                          const SizedBox(height: 2),
                          Text('Та одоо энд байна', textAlign: TextAlign.center, style: nunito(15, 24, 700)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (isCurrent)
                const SizedBox(height: 16)
              else
                LinkButton(label: 'Одоо руу буцах', color: c.ink, onPressed: () => state.setPreviewWeek(current)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: SquareIconButton(
            icon: Icons.chevron_right_rounded,
            label: 'Дараагийн долоо хоног',
            onTap: w >= 41 ? null : () => state.setPreviewWeek(w + 1),
          ),
        ),
      ],
    );
  }
}

void _showWeekPicker(BuildContext context, AppState state) {
  final current = state.gest.week.clamp(1, 41);
  showEnkhekhSheet<void>(
    context: context,
    title: 'Долоо хоног сонгох',
    child: Builder(
      builder: (ctx) {
        final c = ctx.colors;
        Widget cell(int n) {
          final selected = n == state.previewWeek;
          final soft = n <= current;
          return Semantics(
            button: true,
            selected: selected,
            child: Material(
              color: selected ? c.fill : (soft ? c.tint : EnkhekhColors.light),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: n == current ? BorderSide(color: c.fill, width: 2) : BorderSide(color: selected ? c.fill : c.track, width: 1.5),
              ),
              child: InkWell(
                onTap: () {
                  state.setPreviewWeek(n);
                  Navigator.pop(ctx);
                },
                child: SizedBox(
                  height: 48,
                  child: Center(
                    child: Text('$n', style: nunito(17, 23, 800, selected ? EnkhekhColors.paper : (soft ? c.strong : context.colors.ink))),
                  ),
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var row = 0; row < 7; row++)
              Padding(
                padding: EdgeInsets.only(bottom: row == 6 ? 16 : 8),
                child: Row(
                  children: [
                    for (var col = 0; col < 6; col++) ...[
                      if (col > 0) const SizedBox(width: 8),
                      Expanded(child: row * 6 + col < 41 ? cell(row * 6 + col + 1) : const SizedBox.shrink()),
                    ],
                  ],
                ),
              ),
            Text('Одоо: $current-р долоо хоног', style: nunito(14, 21, 600, context.colors.sub)),
          ],
        );
      },
    ),
  );
}

class _BabyCard extends StatelessWidget {
  const _BabyCard({required this.state, required this.info});
  final AppState state;
  final WeekInfo info;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final week = state.previewWeek;
    final own = week == state.gest.week.clamp(1, 41);
    final art = weekArtAsset(week);
    return AppCard(
      radius: 24,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 410 / 308,
            child: BabyGrowth(
              active: own && state.tab == MomTab.tracker,
              child: art.isEmpty
                  ? ColoredBox(color: c.tile, child: Icon(Icons.favorite_border_rounded, size: 88, color: c.strong))
                  : Image.asset(art, fit: BoxFit.cover, alignment: Alignment.topCenter, semanticLabel: 'Хүүхдийн хөгжлийн зураг'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(info.title, style: nunito(20, 28, 800)),
                const SizedBox(height: 10),
                Text(info.baby, style: nunito(16, 25, 600)),
                const SizedBox(height: 10),
                Text(weekSize(week), style: nunito(16, 24, 800, c.strong)),
                // Also in weeks 1 and 2: the animation shows pictures there too.
                if (art.isNotEmpty || own) ...[
                  const SizedBox(height: 10),
                  Text('Тайлбар зураг. Бодит ЭХО биш.', style: nunito(13, 19, 600, context.colors.sub)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MomCard extends StatelessWidget {
  const _MomCard({required this.info});
  final WeekInfo info;

  @override
  Widget build(BuildContext context) => AppCard(
        radius: 24,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(info.bodyTitle, style: nunito(20, 28, 800)),
            const SizedBox(height: 10),
            Text(info.body, style: nunito(16, 25, 600)),
          ],
        ),
      );
}

class _Bullets extends StatelessWidget {
  const _Bullets({required this.items, this.note});
  final List<Bullet> items;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            Text(items[i].title, style: nunito(16, 24, 800)),
            const SizedBox(height: 3),
            Text(items[i].detail, style: nunito(15, 23, 600)),
          ],
          if (note != null) ...[const SizedBox(height: 16), WarningCallout(note!)],
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final w = state.previewWeek;
    final step = nextProtocol(w);
    final thisWeek = protocolIndexForWeek(w) != null && w == state.gest.week.clamp(1, 41);
    return AppCard(
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${step.index + 1}-р үзлэг · ${thisWeek ? 'Энэ долоо хоногт' : step.period}',
            style: nunito(15, 22, 700, context.colors.strong),
          ),
          const SizedBox(height: 6),
          Text(step.title, style: nunito(20, 28, 800)),
          const SizedBox(height: 14),
          ProtocolTasks(key: ValueKey('plan-${step.index}'), state: state, stepIndex: step.index, tasks: step.tasks),
          const SizedBox(height: 14),
          Text(protocolNote, style: nunito(14, 21, 600, context.colors.sub)),
        ],
      ),
    );
  }
}

class _SafetyCard extends StatelessWidget {
  const _SafetyCard({required this.week});
  final int week;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: EnkhekhColors.dangerBg,
      borderColor: EnkhekhColors.dangerBorder,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Хүлээж болохгүй шинж', style: nunito(17, 24, 800, EnkhekhColors.dangerText)),
          const SizedBox(height: 6),
          Text(safetyNote(week), style: nunito(16, 25, 600, EnkhekhColors.dangerBody)),
          LinkButton(
            label: 'Бүх аюулын шинж',
            arrow: true,
            color: EnkhekhColors.dangerText,
            align: Alignment.centerLeft,
            onPressed: () => showDangerSheet(context),
          ),
        ],
      ),
    );
  }
}

class _VisitPlan extends StatelessWidget {
  const _VisitPlan({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final week = state.gest.week;
    final now = protocolIndexForWeek(week);
    final start = shiftDays(parseIso(state.patient.dueDate()), -280);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Доорх нь Монголын журмын 8 үндсэн үзлэгийн жишиг хугацаа. Таны эмч хувийн онцлогоос хамаарч өөр өдөр товлож болно.',
            style: nunito(14, 21, 600, context.colors.sub),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < protocolSteps.length; i++)
            Semantics(
              button: true,
              child: InkWell(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProtocolScreen(state: state, stepIndex: i))),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: c.track))),
                  child: Row(
                    children: [
                      _number(context, i, now: i == now, past: week > protocolWeeks[i]),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(protocolSteps[i].title, style: nunito(16, 23, 800)),
                            Text(
                              '${protocolSteps[i].period} · ${i == now ? 'Энэ долоо хоногт' : monthDay(isoDate(shiftDays(start, protocolWeeks[i] * 7)))}',
                              style: nunito(14, 21, 600, context.colors.sub),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _number(BuildContext context, int i, {required bool now, required bool past}) {
    final c = context.colors;
    final (bg, fg) = now
        ? (c.fill, EnkhekhColors.paper)
        : past
            ? (EnkhekhColors.goodSoft, EnkhekhColors.goodText)
            : (c.tile, c.strong);
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text('${i + 1}', style: nunito(16, 22, 800, fg)),
    );
  }
}
