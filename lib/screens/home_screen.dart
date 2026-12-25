import 'package:flutter/material.dart';

import '../data/content.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import '../widgets/maternity_art.dart';
import 'questions_screen.dart';
import 'sheets.dart';
import 'tips_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = state.patient;
    final g = state.gest;
    final colors = state.colors;
    final appt = p.latestAppointment();
    final unread = p.unreadVisits();
    final t = weekTheme(g.week);
    final referral = p.latestReferral();

    return ListView(
      primary: false,
      padding: tabListPadding(context),
      children: [
        if (referral != null && referral.status != 'closed' && referral.status != 'completed' && referral.motherVisitReportedAt.isEmpty)
          _ReferralBanner(referral: referral, today: todayIso()),
        _DreamHero(g: g, colors: colors),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite, size: 15, color: colors.primary),
            const SizedBox(width: 7),
            const Text('Ээж та өдөр бүр гайхалтай зүйл бүтээж байна.', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFFA77B93))),
          ],
        ),
        const SizedBox(height: 16),
        _AskCard(state: state),
        const SizedBox(height: 16),
        _CalendarCard(state: state),
        const SizedBox(height: 24),
        SectionHead(
          title: 'Танд хэрэгтэй',
          accent: true,
          actionLabel: 'Бүгд',
          onAction: () => state.setTab(MomTab.journal),
        ),
        Row(
          children: [
            _Quick(state: state, icon: Icons.show_chart, label: 'Даралт,\nжин', bg: const Color(0xFFF1ECFF), fg: const Color(0xFF9786C7), onTap: () => showBpSheet(context, state)),
            const SizedBox(width: 10),
            _Quick(state: state, icon: Icons.favorite, label: 'Миний\nмэдрэмж', bg: const Color(0xFFFFF0E9), fg: const Color(0xFFD9897E), onTap: () => showMoodSheet(context, state)),
            const SizedBox(width: 10),
            _Quick(state: state, icon: Icons.child_care, label: 'Ургийн\nхөдөлгөөн', bg: const Color(0xFFE9F8F1), fg: const Color(0xFF70AA90), onTap: () => showKickSheet(context, state)),
            const SizedBox(width: 10),
            _Quick(
              state: state,
              icon: Icons.menu_book,
              label: 'Ээжийн\nзөвлөгөө',
              bg: const Color(0xFFFFF7E4),
              fg: const Color(0xFFC6A268),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TipsScreen(state: state))),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SectionHead(title: 'Дараагийн үзлэг', actionLabel: 'Бүгд', onAction: () => state.setTab(MomTab.visits)),
        _NextVisit(appt: appt, onTap: () => state.setTab(MomTab.visits)),
        const SizedBox(height: 24),
        SectionHead(title: 'Энэ долоо хоногт', actionLabel: 'Хяналт', onAction: () => state.setTab(MomTab.tracker)),
        _WeeklyCard(week: g.week, theme: t, onTap: () => state.setTab(MomTab.tracker)),
        if (unread > 0) ...[
          const SizedBox(height: 24),
          SectionHead(title: 'Эмчээс танд'),
          AppCard(
            gradient: LinearGradient(colors: [colors.soft2, Colors.white]),
            borderColor: colors.accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconBox(icon: Icons.medical_services_outlined, size: 43),
                    const SizedBox(width: 11),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Шинэ заавар ирлээ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                          Text('Таны үзлэгийн цахим дэвтэрт', style: TextStyle(fontSize: 10, color: Color(0xFF8D8291))),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(40)),
                      child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                const Text('Эмчийн бичсэн зөвлөгөө, шинжилгээний зааврыг үзэж танилцаарай.', style: TextStyle(fontSize: 11, height: 1.6, color: Color(0xFF8C7785))),
                const SizedBox(height: 8),
                PrimaryButton(label: 'Үзлэг рүү', onPressed: () {
                  state.setVisitSection('history');
                  state.setTab(MomTab.visits);
                }),
              ],
            ),
          ),
        ],
        const SizedBox(height: 23),
        InkWell(
          onTap: () => showDangerSheet(context),
          borderRadius: BorderRadius.circular(19),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8F8),
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: const Color(0xFFF7E4E5)),
            ),
            child: const Row(
              children: [
                IconBox(icon: Icons.warning_amber_rounded, bg: Color(0xFFFFEDED), color: Color(0xFFB25E68), size: 36),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Яаралтай анхаарах шинжүүд', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFB25E68))),
                      Text('Цус алдах, хөдөлгөөн багасах үед хүлээлгүй эмнэлэгт хандана.', style: TextStyle(fontSize: 10, color: Color(0xFFC19497))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 27),
        const Text(
          'ЭнхЭх · Туршилтын апп · Энэ төхөөрөмжид л хадгална · Бодит эмнэлгийн үйлчилгээ биш',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10, height: 1.65, color: Color(0xFFAD9EAA)),
        ),
      ],
    );
  }
}

class _DreamHero extends StatelessWidget {
  const _DreamHero({required this.g, required this.colors});
  final Gestation g;
  final EnkhekhColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 19),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [colors.soft, colors.soft2, Colors.white]),
        border: Border.all(color: colors.accent.withValues(alpha: 0.46)),
        boxShadow: [BoxShadow(color: colors.primary.withValues(alpha: 0.09), blurRadius: 27, offset: const Offset(0, 16))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, size: 14, color: colors.strong),
              const SizedBox(width: 5),
              Text('ЖИРЭМСНИЙ ТАНЬ АЯЛАЛ', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1, color: colors.strong)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(color: const Color(0xB8FFFFFF), borderRadius: BorderRadius.circular(99)),
                child: Text('${g.trim}-р триместр', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: colors.strong)),
              ),
            ],
          ),
          SizedBox(
            height: 222,
            child: Row(
              children: [
                Expanded(
                  flex: 53,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Бяцхан үртэйгээ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF6C5363))),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${g.week}', style: TextStyle(fontSize: 77, height: 1, fontWeight: FontWeight.w800, letterSpacing: -5, color: colors.strong)),
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(top: 11),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('долоо\nхоног', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, height: 1.25, color: Color(0xFF7D6776))),
                                  const SizedBox(height: 6),
                                  Text('${g.day} өдөр', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: colors.strong)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text.rich(
                          TextSpan(
                            style: const TextStyle(fontSize: 11, height: 1.7, color: Color(0xFF8B7181)),
                            children: [
                              const TextSpan(text: 'Хамтдаа өсөж, өдөр бүр нэг алхам урагшилж байна. '),
                              TextSpan(text: '♡', style: TextStyle(color: colors.primary, fontSize: 17)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(flex: 47, child: MaternityArt(colors: colors, height: 210)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            decoration: BoxDecoration(
              color: const Color(0xBFFFFFFF),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: const Color(0xC7FFFFFF)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.favorite, size: 14, color: colors.strong),
                    const SizedBox(width: 6),
                    const Expanded(child: Text('Таны аяллын явц', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF826879)))),
                    Text('${g.pct}%', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: colors.strong)),
                  ],
                ),
                const SizedBox(height: 8),
                ProgressBar(pct: g.pct.toDouble()),
                const SizedBox(height: 7),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Эхлэл', style: TextStyle(fontSize: 9, color: Color(0xFFB6A1AE))),
                    Text('40 долоо хоног', style: TextStyle(fontSize: 9, color: Color(0xFFB6A1AE))),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AskCard extends StatelessWidget {
  const _AskCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final unread = state.patient.unreadAnswers();
    final waiting = state.patient.questions.where((q) => q.status != 'answered').length;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(23),
        gradient: const LinearGradient(colors: [Colors.white, Color(0xFFFFF2F7), Color(0xFFF0F8FF)]),
        border: Border.all(color: const Color(0xFFF4DAE7)),
        boxShadow: const [BoxShadow(color: Color(0x20A16480), blurRadius: 30, offset: Offset(0, 12))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: const Color(0xFFFCE1EE), borderRadius: BorderRadius.circular(15)),
                child: const Text('✉', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Эмчээсээ асуугаарай ♡', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                    SizedBox(height: 3),
                    Text('Санаа зовсон зүйлээ бичээрэй. Хариуцсан хорооны эмч таны асуултыг хүлээн авна.', style: TextStyle(fontSize: 11, height: 1.65, color: Color(0xFF877A85))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(label: '＋ Асуулт бичих', onPressed: () => showAskSheet(context, state)),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: SecondaryButton(
                  label: unread > 0 ? 'Миний асуултууд ($unread)' : 'Миний асуултууд',
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuestionsScreen(state: state))),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text(waiting > 0 ? '$waiting асуулт хариу хүлээж байна' : 'Хувийн асуултын хэсэг', style: const TextStyle(fontSize: 11, color: Color(0xFF907F90)))),
              Text(unread > 0 ? '$unread шинэ хариу' : 'Яаралтай тусламжийн чат биш', style: TextStyle(fontSize: 11, fontWeight: unread > 0 ? FontWeight.w800 : FontWeight.w400, color: const Color(0xFF907F90))),
            ],
          ),
        ],
      ),
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick({required this.state, required this.icon, required this.label, required this.bg, required this.fg, required this.onTap});
  final AppState state;
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          constraints: const BoxConstraints(minHeight: 108),
          padding: const EdgeInsets.fromLTRB(4, 13, 4, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: state.colors.line),
            boxShadow: const [BoxShadow(color: Color(0x0A5C3446), blurRadius: 24, offset: Offset(0, 9))],
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: fg, size: 23),
              ),
              const SizedBox(height: 10),
              Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, height: 1.35, color: Color(0xFF544453))),
            ],
          ),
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
    final d = appt == null ? null : parseIso(appt!.date);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 82,
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(d == null ? '—' : '${d.day}', style: TextStyle(fontSize: 31, fontWeight: FontWeight.w800, letterSpacing: -1, color: Theme.of(context).colorScheme.secondary)),
                Text(d == null ? 'Товгүй' : '${d.month}-р сар', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.secondary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ЭМЧИЙН ХЯНАЛТ', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.7, color: Theme.of(context).colorScheme.primary)),
                const SizedBox(height: 5),
                Text(appt?.title ?? 'Дараагийн үзлэг товлогдоогүй', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, height: 1.4)),
                const SizedBox(height: 5),
                Text(appt == null ? 'Өрхийн эмчтэйгээ холбогдоорой' : '${appt!.time} цаг · ${appt!.place}', style: const TextStyle(fontSize: 10, color: Color(0xFF9B8B97))),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.secondary),
        ],
      ),
    );
  }
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({required this.week, required this.theme, required this.onTap});
  final int week;
  final WeekThemeCopy theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      gradient: const LinearGradient(colors: [Color(0xFFF5FBF5), Colors.white]),
      borderColor: const Color(0xFFE8EEEA),
      child: Row(
        children: [
          Container(
            width: 67,
            height: 74,
            decoration: BoxDecoration(color: const Color(0xFFE4F3E7), borderRadius: BorderRadius.circular(21)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$week', style: const TextStyle(fontSize: 29, fontWeight: FontWeight.w900, letterSpacing: -1, color: Color(0xFF6A9677))),
                const Text('WEEK', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.3, color: Color(0xFF6A9677))),
              ],
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(theme.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text(theme.sub, style: const TextStyle(fontSize: 10, height: 1.6, color: Color(0xFF8B948F))),
                const SizedBox(height: 6),
                const Text('Долоо хоногоо дэлгэрэнгүй үзэх →', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF649476))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferralBanner extends StatelessWidget {
  const _ReferralBanner({required this.referral, required this.today});
  final Referral referral;
  final String today;

  @override
  Widget build(BuildContext context) {
    final past = referral.dueDate.compareTo(today) < 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: () => showReferralSheet(context, referral),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: past ? const [Color(0xFFFFF0F1), Colors.white] : const [Color(0xFFFFF4E9), Colors.white]),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: past ? const Color(0xFFF2C9D1) : const Color(0xFFF1D7BA)),
          ),
          child: Row(
            children: [
              Text(past ? '!' : '▣', style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(past ? 'Дүүргийн үзлэгийн хугацаа хэтэрсэн' : 'Дүүргийн эмнэлэгт үзүүлэх шаардлагатай', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: past ? const Color(0xFFAA4C60) : const Color(0xFF805A36))),
                    Text(past ? '${niceDate(referral.dueDate)}-нд очих ёстой байсан.' : '${niceDate(referral.dueDate)} хүртэл', style: TextStyle(fontSize: 10, color: past ? const Color(0xFFAA4C60) : const Color(0xFF805A36))),
                  ],
                ),
              ),
              Text('Үзэх', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: past ? const Color(0xFFAA4C60) : const Color(0xFF805A36))),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final month = state.calMonth;
    final first = DateTime(month.year, month.month, 1);
    final firstOffset = (first.weekday + 6) % 7;
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    final total = ((firstOffset + lastDay) / 7).ceil() * 7;
    final today = todayIso();
    final p = state.patient;
    final due = p.dueDate();

    Set<String> typesFor(String date) {
      final out = <String>{};
      for (final a in p.appointments) {
        if (a.date == date && a.status != 'cancelled') out.add('visit');
      }
      for (final v in p.visits) {
        if (v.date == date) out.add('visit');
      }
      if (p.measurements.any((m) => m.date == date) || p.symptoms.any((s) => s.date == date) || p.kicks.any((k) => k.date == date)) {
        out.add('journal');
      }
      if (date == due) out.add('due');
      return out;
    }

    return AppCard(
      padding: const EdgeInsets.fromLTRB(15, 18, 15, 17),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ХУВААРЬ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Theme.of(context).colorScheme.primary)),
                    Text('${month.year} · ${mongolianMonths[month.month - 1]}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
                  ],
                ),
              ),
              _round(context, Icons.chevron_left, () => state.setCalMonth(DateTime(month.year, month.month - 1))),
              const SizedBox(width: 5),
              TextButton(
                onPressed: () {
                  final n = DateTime.now();
                  state.setCalMonth(DateTime(n.year, n.month));
                  state.setCalDate(todayIso());
                },
                child: const Text('Өнөөдөр', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
              ),
              _round(context, Icons.chevron_right, () => state.setCalMonth(DateTime(month.year, month.month + 1))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in const ['Да', 'Мя', 'Лх', 'Пү', 'Ба', 'Бя', 'Ня'])
                Expanded(child: Center(child: Text(d, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFA29AA5))))),
            ],
          ),
          const SizedBox(height: 5),
          for (var row = 0; row < total / 7; row++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: Builder(
                      builder: (_) {
                        final idx = row * 7 + col;
                        final day = idx - firstOffset + 1;
                        if (day < 1 || day > lastDay) return const SizedBox(height: 54);
                        final date = isoDate(DateTime(month.year, month.month, day));
                        final selected = date == state.calDate;
                        final isToday = date == today;
                        final dots = typesFor(date);
                        return GestureDetector(
                          onTap: () => state.setCalDate(date),
                          child: Container(
                            height: 54,
                            margin: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              color: selected ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12) : null,
                              borderRadius: BorderRadius.circular(13),
                              border: selected ? Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)) : null,
                            ),
                            child: Column(
                              children: [
                                const SizedBox(height: 5),
                                Container(
                                  width: 29,
                                  height: 27,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected ? Theme.of(context).colorScheme.primary : null,
                                    borderRadius: BorderRadius.circular(10),
                                    border: isToday && !selected ? Border.all(color: Theme.of(context).colorScheme.primary) : null,
                                  ),
                                  child: Text('$day', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: selected ? Colors.white : null)),
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (dots.contains('visit')) _dot(const Color(0xFFE895B8)),
                                    if (dots.contains('journal')) _dot(const Color(0xFF80BFA7)),
                                    if (dots.contains('due')) _dot(const Color(0xFFD59B4F)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 11,
            children: const [
              _Legend(color: Color(0xFFE895B8), label: 'Үзлэг'),
              _Legend(color: Color(0xFF80BFA7), label: 'Тэмдэглэл'),
              _Legend(color: Color(0xFFD59B4F), label: 'Төрөх өдөр'),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(child: Text(niceDate(state.calDate), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800))),
              Text(state.calDate == today ? 'Өнөөдөр' : '', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
            ],
          ),
          const SizedBox(height: 12),
          Builder(builder: (_) {
            final events = typesFor(state.calDate);
            if (events.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFFAF9FB), borderRadius: BorderRadius.circular(15)),
                child: Text('Энэ өдөр товлолт, тэмдэглэл алга.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, height: 1.7, color: Theme.of(context).hintColor)),
              );
            }
            return Column(
              children: [
                if (events.contains('visit'))
                  _eventRow(context, Icons.calendar_today, 'Үзлэг / товлолт', 'Энэ өдөр үзлэг эсвэл товлолт бүртгэгдсэн.'),
                if (events.contains('journal'))
                  _eventRow(context, Icons.edit_note, 'Өөрийн тэмдэглэл', 'Даралт, мэдрэмж эсвэл хөдөлгөөний тэмдэглэл бий.'),
                if (events.contains('due'))
                  _eventRow(context, Icons.child_care, 'Тооцоолсон төрөх өдөр', 'Ойролцоолол. Эмчийн бодит төлөвлөгөө давуу.'),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _round(BuildContext context, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Icon(icon, size: 18, color: Theme.of(context).colorScheme.secondary),
      ),
    );
  }

  Widget _dot(Color c) => Container(width: 5, height: 5, margin: const EdgeInsets.symmetric(horizontal: 1.5), decoration: BoxDecoration(color: c, shape: BoxShape.circle));

  Widget _eventRow(BuildContext context, IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(color: const Color(0xFFFAF9FB), borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFF1EDF2))),
        child: Row(
          children: [
            IconBox(icon: icon, size: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                  Text(desc, style: TextStyle(fontSize: 10, height: 1.6, color: Theme.of(context).hintColor)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 9, color: Color(0xFF918997))),
      ],
    );
  }
}
