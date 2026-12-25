import 'package:flutter/material.dart';

import '../data/content.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import 'protocol_screen.dart';
import 'sheets.dart';

class TrackerScreen extends StatelessWidget {
  const TrackerScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final g = state.gest;
    final w = state.previewWeek;
    final p = state.patient;
    final prog = ((g.total / 280) * 100).clamp(0, 100);
    final segments = [13, 15, 12];
    final filled = List.generate(3, (i) {
      const start = [0, 13, 28];
      final seen = (g.week - start[i]).clamp(0, segments[i]);
      return ((seen / segments[i]) * 100).round();
    });
    final info = weekInfoFor(w);
    final matching = protocolIndexForWeek(w);
    final next = nextProtocol(w);
    final appt = p.latestAppointment();
    final art = weekArtAsset(w);

    return ListView(
      primary: false,
      padding: tabListPadding(context),
      children: [
        PageIntro(
          eyebrow: '40 ДОЛОО ХОНОГИЙН АЯЛАЛ',
          title: 'Хүүхдийн хөгжил ба хяналт',
          desc: '1–41 долоо хоног · хөгжлийн зураг, ээжийн бие, үзлэгийн бэлтгэл.',
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 23, 20, 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(colors: [state.colors.soft, state.colors.soft2, Colors.white]),
            border: Border.all(color: state.colors.line),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.favorite, size: 14, color: state.colors.strong),
                  const SizedBox(width: 6),
                  Text('ЖИРЭМСНИЙ ЯВЦ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: state.colors.strong)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: state.colors.line)),
                    child: Text('${g.trim}-р триместр', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: state.colors.strong)),
                  ),
                ],
              ),
              const SizedBox(height: 19),
              Row(
                children: [
                  _Ring(pct: prog.toDouble(), week: g.week, day: g.day, colors: state.colors),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Таны бяцхан аялал ♡', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.7, height: 1.2)),
                        const SizedBox(height: 9),
                        Text('Тооцоолсон хугацааны ${prog.round()}% өнгөрсөн. Долоо хоног бүр өөрийн хурдаар урагшилж байна.', style: TextStyle(fontSize: 11, height: 1.7, color: Theme.of(context).hintColor)),
                        const SizedBox(height: 11),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
                          decoration: BoxDecoration(color: const Color(0xBEFFFFFF), borderRadius: BorderRadius.circular(10)),
                          child: Text('📅 Төрөх өдөр: ${monthDay(p.dueDate())}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: state.colors.strong)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Expanded(
                      flex: segments[i],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(value: filled[i] / 100, minHeight: 9, backgroundColor: const Color(0xB5FFFFFF), color: state.colors.primary),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('1-р триместр', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF8D8291))),
                  Text('2-р триместр', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF8D8291))),
                  Text('3-р триместр', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF8D8291))),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _count(context, '${g.remaining}', 'тооцоолсон хоног үлдсэн'),
            const SizedBox(width: 8),
            _count(context, '${g.trim}/3', 'одоогийн триместр'),
            const SizedBox(width: 8),
            _count(context, '${p.visits.length}', 'бүртгэлтэй үзлэг'),
          ],
        ),
        const SizedBox(height: 24),
        SectionHead(
          title: 'Долоо хоногоо судлах',
          actionLabel: 'Одоо',
          onAction: () => state.setPreviewWeek(g.week.clamp(1, 41)),
        ),
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: state.colors.line)),
          child: Row(
            children: [
              _shiftBtn(context, Icons.chevron_left, w == 1 ? null : () => state.setPreviewWeek(w - 1)),
              Expanded(
                child: Column(
                  children: [
                    Text('$w-р долоо хоног${w == g.week ? ' · Одоо' : ''}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    Text('${trimesterLabel(w)} · Дэлгэрэнгүй танилцуулга', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
                  ],
                ),
              ),
              _shiftBtn(context, Icons.chevron_right, w == 41 ? null : () => state.setPreviewWeek(w + 1)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 62,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 41,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final n = i + 1;
              final active = n == w;
              return GestureDetector(
                onTap: () => state.setPreviewWeek(n),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 52,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: active ? state.colors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: active ? state.colors.primary : (n == g.week ? state.colors.accent : state.colors.line)),
                    boxShadow: active ? [BoxShadow(color: state.colors.primary.withValues(alpha: 0.18), blurRadius: 16, offset: const Offset(0, 7))] : null,
                  ),
                  child: Column(
                    children: [
                      Text('$n', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: active ? Colors.white : EnkhekhColors.ink)),
                      Text('7 хон', style: TextStyle(fontSize: 10, color: active ? Colors.white70 : const Color(0xFF9B95A1))),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 13),
        AppCard(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${trimesterLabel(w)} · ДОЛОО ХОНОГИЙН ТЭМДЭГЛЭЛ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: state.colors.accent, letterSpacing: 0.6)),
                        Text('$w-р долоо хоног', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
                      ],
                    ),
                  ),
                  Container(
                    width: 33,
                    height: 33,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: state.colors.line)),
                    child: Text('♡', style: TextStyle(color: state.colors.accent, fontSize: 18)),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: const Color(0xFFF8F5F7), borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    for (final item in [('baby', 'Хүүхдийн өсөлт'), ('body', 'Ээжийн бие'), ('plan', 'Хяналтын бэлтгэл')])
                      Expanded(
                        child: GestureDetector(
                          onTap: () => state.setTrackView(item.$1),
                          child: Container(
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: state.trackView == item.$1 ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(11),
                              boxShadow: state.trackView == item.$1 ? const [BoxShadow(color: Color(0x0D70566A), blurRadius: 12, offset: Offset(0, 4))] : null,
                            ),
                            child: Text(item.$2, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: state.trackView == item.$1 ? state.colors.strong : const Color(0xFF958A9A))),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 13),
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    if (art.isEmpty)
                      Container(
                        height: 255,
                        width: double.infinity,
                        color: const Color(0xFFFAE0EE),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('✿', style: TextStyle(fontSize: 100, color: Color(0xFFCF83A7))),
                            Text('Жирэмсний хугацааны тооллын эхлэл', style: TextStyle(fontSize: 11, color: Color(0xFF906F83))),
                          ],
                        ),
                      )
                    else
                      Image.asset(art, height: 255, width: double.infinity, fit: BoxFit.cover),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(color: const Color(0xEBFFFEFA), borderRadius: BorderRadius.circular(99)),
                        child: Text('${trimesterLabel(w)} · $w-р долоо хоног', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF98607C))),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(17, 47, 17, 15),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00FFFBFB), Color(0xFCFFFDFD)]),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(info.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.45)),
                            const Text('Хөгжлийн үе шатыг тайлбарласан зураг · бодит ЭХО биш', style: TextStyle(fontSize: 10, color: Color(0xFF917888))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (state.trackView == 'plan') ...[
                Text('Хяналтын тов, хийх бэлтгэл', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: state.colors.accent)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: matching != null ? const Color(0xFFF9E5EE) : const Color(0xFFEDF9F6),
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: matching != null ? const Color(0xFFF2C8D9) : const Color(0xFFCFECE1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(matching != null ? '✦ ЭНЭ ДОЛОО ХОНОГТ' : '✦ ДАРААГИЙН ХЯНАЛТ', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF248F7D))),
                      const SizedBox(height: 13),
                      Text('№${next.index + 1} · ${next.title}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF223F4A))),
                      const SizedBox(height: 9),
                      Text(
                        matching != null ? 'Таны хяналтын жишиг хугацаа энэ долоо хоногт таарч байна. Эмчийн бодит товыг шалгаарай.' : '${next.period} орчимд хийх журмын хяналт. Эмчийн тогтоосон тов давуу хүчинтэй.',
                        style: const TextStyle(fontSize: 12, height: 1.8, color: Color(0xFF66817E)),
                      ),
                      const SizedBox(height: 12),
                      PrimaryButton(
                        label: 'Үзлэг, шинжилгээний checklist харах',
                        expand: true,
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProtocolScreen(state: state, stepIndex: next.index))),
                      ),
                      if (appt != null) ...[
                        const SizedBox(height: 8),
                        Text('📅 Эмчийн тов: ${niceDate(appt.date)} · ${appt.time} · ${appt.place}', style: const TextStyle(fontSize: 10, height: 1.7, color: Color(0xFF688581))),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _prep('01', info.action),
                _prep('02', 'Эмнэлэгт асуух асуулт, өмнөх шинжилгээний хариугаа бэлдээрэй.'),
                _prep('03', 'Аюулын шинж илэрвэл товыг хүлээлгүй эмчид хандаарай.'),
              ] else ...[
                _focusCard(context, state.trackView == 'body', info, w),
                const SizedBox(height: 10),
                _detailCard(context, state.trackView == 'body', w),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: const Color(0xFFF2FAF7), borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFFCCE8DD))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ЭМЧИЙН ЗӨВЛӨМЖИД ТУЛГУУРЛАСАН', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF348F79))),
                      const SizedBox(height: 3),
                      const Text('Энэ долоо хоногт анхаарах нь', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF234F46))),
                      const SizedBox(height: 11),
                      Text(info.action, style: const TextStyle(fontSize: 12, height: 1.7, color: Color(0xFF476B62))),
                      const SizedBox(height: 11),
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD9EDE4))),
                        child: Text(safetyNote(w), style: const TextStyle(fontSize: 11, height: 1.65, color: Color(0xFF647B76))),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(child: Text('Хяналтын замын зураг', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
            const BadgeChip('ЖУРАМ · 8 ҮЗЛЭГ'),
          ],
        ),
        const SizedBox(height: 13),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Доорх нь Монголын журмын 8 үндсэн үзлэгийн жишиг хугацаа. Таны эмч хувийн онцлогоос хамаарч өөр өдөр товлож болно.', style: TextStyle(fontSize: 12, height: 1.75, color: Theme.of(context).hintColor)),
              const SizedBox(height: 15),
              for (var i = 0; i < protocolWeeks.length; i++)
                Builder(builder: (_) {
                  final week = protocolWeeks[i];
                  final around = g.week == week || (g.week - week).abs() <= 1;
                  final start = shiftDays(parseIso(p.dueDate()), -280);
                  final estimated = isoDate(shiftDays(start, week * 7));
                  return InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProtocolScreen(state: state, stepIndex: i))),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
                      decoration: BoxDecoration(
                        color: around ? state.colors.soft2 : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: around ? state.colors.accent : state.colors.line),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: around ? state.colors.soft : const Color(0xFFF6F2F8), borderRadius: BorderRadius.circular(13)),
                            child: Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.w800, color: around ? state.colors.strong : const Color(0xFF9B8DB1))),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${i == 0 ? '10 долоо хоног хүртэл' : '$week долоо хоног'} · ${monthDay(estimated)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                                Text(protocolSteps[i].title, style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
                              ],
                            ),
                          ),
                          BadgeChip(around ? 'Ойролцоо' : g.week > week ? 'Өнгөрсөн' : 'Ирээдүйд', good: g.week > week),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: () => showDangerSheet(context),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: const Color(0xFFFFFAFA), borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFFF7E0DF))),
            child: const Row(
              children: [
                IconBox(icon: Icons.info_outline, bg: Color(0xFFFFF0F0), color: Color(0xFFBA626B)),
                SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Яаралтай тусламжийн дохио', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFB4525E))),
                      Text('Цус алдах, ус гарах, хүчтэй толгой өвдөх, хараа өөрчлөгдөх, ургийн хөдөлгөөн багасах үед хүлээлгүй эмнэлэгтэй холбоо барина уу.', style: TextStyle(fontSize: 11, height: 1.65, color: Color(0xFF8D7E83))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _count(BuildContext context, String v, String l) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).dividerColor)),
        child: Column(
          children: [
            Text(v, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.secondary)),
            Text(l, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
          ],
        ),
      ),
    );
  }

  Widget _shiftBtn(BuildContext context, IconData icon, VoidCallback? onTap) {
    return IconButton(
      onPressed: onTap,
      style: IconButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08)),
      icon: Icon(icon, color: Theme.of(context).colorScheme.secondary),
    );
  }

  Widget _prep(String n, String text) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFF4EAF0))),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
            decoration: BoxDecoration(color: const Color(0xFFE9F6F0), borderRadius: BorderRadius.circular(10)),
            child: Text(n, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF198B7C))),
          ),
          const SizedBox(width: 13),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, height: 1.7, color: Color(0xFF676D73)))),
        ],
      ),
    );
  }

  Widget _focusCard(BuildContext context, bool body, dynamic info, int w) {
    final chips = body
        ? ['${trimesterLabel(w)} · $w-р долоо хоног', 'Ээжид илэрч болох нийтлэг шинж', 'Шинж тэмдэггүй байх нь мөн хэвийн']
        : ['${trimesterLabel(w)} · $w-р долоо хоног', 'Ойролцоох хэмжээ: ${weekSize(w)}', 'Өсөлт нь хүн бүрд бага зэрэг ялгаатай'];
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [state.colors.soft, Colors.white]),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0DBE5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBox(icon: body ? Icons.favorite : Icons.child_care, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(body ? 'ЭЭЖИЙН БИЕ' : 'ХҮҮХДИЙН ӨСӨЛТ', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.85, color: state.colors.accent)),
                const SizedBox(height: 5),
                Text(body ? info.bodyTitle as String : info.title as String, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: state.colors.strong)),
                const SizedBox(height: 5),
                Text(body ? info.body as String : info.baby as String, style: TextStyle(fontSize: 12, height: 1.65, color: Theme.of(context).hintColor)),
                const SizedBox(height: 11),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final c in chips)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99), border: Border.all(color: const Color(0xFFEFD9E3))),
                        child: Text(c, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF8A5F76))),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailCard(BuildContext context, bool body, int w) {
    final items = body ? momBullets(w) : babyBullets(w);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(body ? 'ЭЭЖИД ИЛЭРЧ БОЛОХ ШИНЖ' : 'ЭНЭ ДОЛОО ХОНОГТ ЮУ ХӨГЖИЖ БАЙНА ВЭ?', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: state.colors.accent)),
          const SizedBox(height: 5),
          Text(body ? 'Өөрийгөө ажиглах зүйлс' : 'Хүүхдийн хөгжлийн онцлох өөрчлөлтүүд', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (final b in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: const Color(0xFFF4FBF8), shape: BoxShape.circle, border: Border.all(color: const Color(0xFFD8ECE4))),
                    child: const Text('✓', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF2E9A74))),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        Text(b.detail, style: TextStyle(fontSize: 12, height: 1.55, color: Theme.of(context).hintColor)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Container(
            margin: const EdgeInsets.only(top: 11),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFF7FCFA), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFDCEFE7))),
            child: Text(
              body
                  ? 'Тэмдэглэл: Шинж тэмдэг хүн бүрд өөр байж болно. Огцом өвдөлт, цус алдалт, шингэн гоожих, ухаан балартах зэрэг тохиолдолд товоо хүлээлгүй эмчид хандана уу.'
                  : 'Санамж: Зураг нь уран дүрслэл тул бодит хэмжээ, жин, байрлалыг зөвхөн ЭХО болон эмчийн үзлэгээр үнэлнэ.',
              style: const TextStyle(fontSize: 11, height: 1.6, color: Color(0xFF507266)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.pct, required this.week, required this.day, required this.colors});
  final double pct;
  final int week;
  final int day;
  final dynamic colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      height: 148,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 148,
            height: 148,
            child: CircularProgressIndicator(
              value: (pct / 100).clamp(0, 1),
              strokeWidth: 12,
              backgroundColor: const Color(0xC2FFFFFF),
              color: colors.primary,
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$week', style: TextStyle(fontSize: 45, height: 0.95, letterSpacing: -2, fontWeight: FontWeight.w800, color: colors.strong)),
              Text('долоо хоног', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: colors.strong)),
              Text('$day өдөр', style: TextStyle(fontSize: 10, color: Theme.of(context).hintColor)),
            ],
          ),
        ],
      ),
    );
  }
}
