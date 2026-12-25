import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';
import '../utils/emergency.dart';
import '../widgets/common.dart';
import 'questions_screen.dart';
import 'sheets.dart';
import 'tips_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = state.patient;
    final name = p.name.trim();
    final unread = p.unreadVisits();
    final answers = p.unreadAnswers();
    final referral = p.latestReferral();
    final showReferral = referral != null &&
        referral.status != 'closed' &&
        referral.status != 'completed' &&
        referral.motherVisitReportedAt.isEmpty;

    return TabPage(
      onRefresh: state.refreshPatient,
      children: [
        PageTitle(name.isEmpty ? 'Сайн байна уу' : 'Сайн байна уу, $name'),
        if (showReferral) ...[_ReferralBanner(referral: referral), const SizedBox(height: 16)],
        _WeekCard(state: state),
        if (unread > 0) ...[const SizedBox(height: 16), _UnreadBanner(state: state, count: unread)],
        const _SectionTitle('Дараагийн үзлэг'),
        _NextVisit(
          appt: p.latestAppointment(),
          onTap: () {
            state.setVisitSection('upcoming');
            state.setTab(MomTab.visits);
          },
        ),
        const _SectionTitle('Өнөөдөр тэмдэглэх'),
        Row(
          children: [
            _Quick(
              icon: Icons.monitor_heart_outlined,
              label: 'Даралт, жин',
              color: EnkhekhColors.lavender,
              bg: EnkhekhColors.lavenderBg,
              onTap: () => showBpSheet(context, state),
            ),
            const SizedBox(width: 10),
            _Quick(
              icon: Icons.sentiment_satisfied_alt_outlined,
              label: 'Мэдрэмж',
              color: EnkhekhColors.peach,
              bg: EnkhekhColors.peachBg,
              onTap: () => showMoodSheet(context, state),
            ),
            const SizedBox(width: 10),
            _Quick(
              icon: Icons.favorite_border_rounded,
              label: 'Хөдөлгөөн',
              color: EnkhekhColors.good,
              bg: EnkhekhColors.mintBg,
              onTap: () => showKickSheet(context, state),
            ),
          ],
        ),
        const SizedBox(height: 24),
        RowsCard(
          rows: [
            ActionRow(
              icon: Icons.help_outline_rounded,
              label: 'Эмчээс асуух',
              trailing: answers > 0 ? CountBadge(answers) : null,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuestionsScreen(state: state))),
            ),
            ActionRow(
              icon: Icons.auto_stories_outlined,
              label: 'Ээжийн зөвлөгөө',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TipsScreen(state: state))),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          color: EnkhekhColors.dangerBg,
          borderColor: EnkhekhColors.dangerBorder,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Биеэ муу мэдэрч байна уу?', style: nunito(17, 24, 800, EnkhekhColors.dangerText)),
              const SizedBox(height: 4),
              Text('Цус алдах, хөдөлгөөн багасах үед хүлээлгүй эмнэлэгт хандана.', style: nunito(15, 22, 600, EnkhekhColors.dangerBody)),
              const SizedBox(height: 12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: DangerButton(
                        label: '$emergencyNumber залгах',
                        icon: Icons.phone_outlined,
                        compact: true,
                        onPressed: () => callEmergency(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DangerButton(label: 'Аюулын шинж', compact: true, outlined: true, onPressed: () => showDangerSheet(context)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 10),
        child: Semantics(header: true, child: Text(text, style: nunito(19, 26, 800))),
      );
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final g = state.gest;
    final c = context.colors;
    final blue = state.patient.babyTheme == BabyTheme.boy;
    return AppCard(
      radius: 24,
      onTap: () => state.setTab(MomTab.tracker),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('${g.week}', style: nunito(72, 72, 800, c.strong).copyWith(letterSpacing: -2)),
                    ),
                    const SizedBox(height: 4),
                    Text('долоо хоног', style: nunito(20, 26, 800)),
                    const SizedBox(height: 4),
                    Text('${g.day} өдөр', style: nunito(16, 24, 600, EnkhekhColors.sub)),
                  ],
                ),
              ),
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(78), bottom: Radius.circular(20)),
                child: Image.asset(
                  blue ? 'assets/home_mother_blue.webp' : 'assets/home_mother.webp',
                  width: 156,
                  height: 190,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ProgressBar(pct: g.pct.toDouble()),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text('Төрөх өдөр: ${monthDay(state.patient.dueDate())}', style: nunito(15, 22, 700)),
              Text('${g.remaining} хоног', style: nunito(15, 22, 700, EnkhekhColors.sub)),
            ],
          ),
        ],
      ),
    );
  }
}

class _UnreadBanner extends StatelessWidget {
  const _UnreadBanner({required this.state, required this.count});
  final AppState state;
  final int count;

  @override
  Widget build(BuildContext context) {
    final fill = context.colors.fill;
    return AppCard(
      color: fill,
      borderColor: fill,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: () {
        state.setVisitSection('history');
        state.setTab(MomTab.visits);
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 42),
        child: Row(
          children: [
            const Icon(Icons.chat_bubble_outline_rounded, size: 25, color: EnkhekhColors.paper),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                count == 1 ? 'Эмчээс шинэ заавар ирлээ' : 'Эмчээс $count шинэ заавар ирлээ',
                style: nunito(17, 24, 800, EnkhekhColors.paper),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, size: 26, color: EnkhekhColors.paper),
          ],
        ),
      ),
    );
  }
}

class _NextVisit extends StatelessWidget {
  const _NextVisit({required this.appt, required this.onTap});
  final Appointment? appt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final a = appt;
    final d = a == null ? null : parseIso(a.date);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          if (d == null)
            IconTile(icon: Icons.calendar_today_outlined, color: c.strong, bg: c.soft)
          else
            DateTile(day: d.day, month: d.month),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (a == null) ...[
                  Text('Дараагийн үзлэг товлогдоогүй', style: nunito(17, 24, 800)),
                  const SizedBox(height: 2),
                  Text('Өрхийн эмчтэйгээ холбогдоорой', style: nunito(15, 22, 600, EnkhekhColors.sub)),
                ] else ...[
                  Text(a.time.isEmpty ? 'Цаг тодорхойгүй' : '${a.time} цагт', style: nunito(17, 24, 800)),
                  const SizedBox(height: 2),
                  Text(a.place.isEmpty ? 'Байршил тодорхойгүй' : a.place, style: nunito(15, 22, 600, EnkhekhColors.sub)),
                  const SizedBox(height: 2),
                  Text(daysLeft(a.date), style: nunito(15, 22, 700, c.strong)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, size: 26, color: c.strong),
        ],
      ),
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick({required this.icon, required this.label, required this.color, required this.bg, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        child: AppCard(
          onTap: onTap,
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 14),
          child: Column(
            children: [
              IconTile(icon: icon, color: color, bg: bg, size: 52),
              const SizedBox(height: 10),
              // The same height in all three, also when one label is shrunk to fit.
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(20),
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: nunito(15, 20, 700))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReferralBanner extends StatelessWidget {
  const _ReferralBanner({required this.referral});
  final Referral referral;

  @override
  Widget build(BuildContext context) {
    final past = referral.dueDate.compareTo(todayIso()) < 0;
    final color = past ? EnkhekhColors.dangerText : EnkhekhColors.amberText;
    return AppCard(
      onTap: () => showReferralSheet(context, referral),
      color: past ? EnkhekhColors.dangerBg : EnkhekhColors.amberBg,
      borderColor: past ? EnkhekhColors.dangerBorder : EnkhekhColors.amberBorder,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, size: 26, color: color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(past ? 'Дүүргийн үзлэгийн хугацаа хэтэрсэн' : 'Дүүргийн эмнэлэгт үзүүлэх шаардлагатай', style: nunito(17, 24, 800, color)),
                const SizedBox(height: 2),
                Text(
                  past ? '${niceDate(referral.dueDate)}-нд очих ёстой байсан.' : '${niceDate(referral.dueDate)} хүртэл',
                  style: nunito(15, 22, 600, color),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, size: 26, color: color),
        ],
      ),
    );
  }
}
