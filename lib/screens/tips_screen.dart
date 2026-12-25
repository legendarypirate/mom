import 'package:flutter/material.dart';

import '../data/content.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key, required this.state});
  final AppState state;

  IconData _icon(String name) {
    switch (name) {
      case 'sun':
        return Icons.wb_sunny_outlined;
      case 'shield':
        return Icons.shield_outlined;
      case 'book':
        return Icons.menu_book_outlined;
      case 'activity':
        return Icons.directions_walk;
      case 'baby':
        return Icons.child_care;
      case 'calendar':
        return Icons.calendar_today;
      case 'clipboard':
        return Icons.assignment_outlined;
      case 'alert':
        return Icons.warning_amber_rounded;
      default:
        return Icons.favorite;
    }
  }

  Color _bg(String color) {
    switch (color) {
      case 'lavender':
        return const Color(0xFFF2EFFC);
      case 'mint':
        return const Color(0xFFE9F8F3);
      case 'sky':
        return const Color(0xFFEAF5FF);
      case 'rose':
        return const Color(0xFFFFF0F1);
      default:
        return const Color(0xFFFFF0F6);
    }
  }

  Color _fg(String color) {
    switch (color) {
      case 'lavender':
        return const Color(0xFF8A7AB4);
      case 'mint':
        return const Color(0xFF4A9C86);
      case 'sky':
        return const Color(0xFF5E91BC);
      case 'rose':
        return const Color(0xFFD56570);
      default:
        return const Color(0xFFA76386);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = state.gest;
    final w = g.week.clamp(1, 41);
    final tr = adviceTrimester(w);
    final shown = filteredArticles(state.tipsCategory, tr);
    final high = weeklyHighlights(w);
    final trText = ['', '1-р триместр', '2-р триместр', '3-р триместр'][tr];

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Scaffold(
      backgroundColor: state.colors.bg,
      appBar: AppBar(
        title: const Text('Зөвлөгөө', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 225),
            padding: const EdgeInsets.fromLTRB(22, 25, 22, 22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(27),
              gradient: LinearGradient(colors: [state.colors.soft, state.colors.soft2, const Color(0xFFEAF7F5)]),
              border: Border.all(color: state.colors.line),
            ),
            child: Stack(
              children: [
                Positioned(right: -8, top: 20, child: Text('✿', style: TextStyle(fontSize: 90, color: state.colors.accent.withValues(alpha: 0.65)))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('♡ ЭНХЭХ · ЭЭЖИЙН ХАЛАМЖ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: state.colors.strong, letterSpacing: 1.1)),
                    const SizedBox(height: 12),
                    const Text('Ээж, танд', style: TextStyle(fontSize: 27, height: 1.22, fontWeight: FontWeight.w800, letterSpacing: -0.65)),
                    Text('зориулсан зөвлөгөө', style: TextStyle(fontSize: 27, height: 1.22, fontWeight: FontWeight.w800, color: state.colors.strong, letterSpacing: -0.65)),
                    const SizedBox(height: 9),
                    const Text('Урт нийтлэлгүй. Таны жирэмсний үед хэрэгтэй хамгийн чухал зөвлөгөө.', style: TextStyle(fontSize: 12, height: 1.72, color: Color(0xFF826E7A))),
                    const SizedBox(height: 19),
                    Wrap(
                      spacing: 7,
                      children: [
                        _badge('📅 $w-р долоо хоног'),
                        _badge(trText),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ТАНД ЭНЭ ДОЛОО ХОНОГТ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFAF587F))),
                          Text('Энэ 3 зүйлийг санаарай', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: state.colors.soft2, borderRadius: BorderRadius.circular(16)),
                      child: Text('$w', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: state.colors.strong)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (final t in high)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 21,
                          height: 21,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(color: Color(0xFFEAF8F3), shape: BoxShape.circle),
                          child: const Icon(Icons.check, size: 14, color: Color(0xFF279783)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(t, style: const TextStyle(fontSize: 12, height: 1.55, color: Color(0xFF665866)))),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                SecondaryButton(
                  label: '8 үзлэгийн хяналтаа харах',
                  expand: true,
                  onPressed: () {
                    Navigator.pop(context);
                    state.setTab(MomTab.tracker);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('МЭРГЭЖЛИЙН ЭХ СУРВАЛЖИД ТУЛГУУРЛАСАН', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: Color(0xFFAF587F))),
                    Text('Танд хэрэгтэй мэдээлэл', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Text('${shown.length} зөвлөгөө', style: const TextStyle(fontSize: 10, color: Color(0xFF907F8D))),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: adviceCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 7),
              itemBuilder: (_, i) {
                final cat = adviceCategories[i];
                return Pill(label: cat.$2, selected: state.tipsCategory == cat.$1, onTap: () => state.setTipsCategory(cat.$1));
              },
            ),
          ),
          const SizedBox(height: 10),
          for (final a in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () => showArticleSheet(context, a),
                padding: const EdgeInsets.all(13),
                child: Row(
                  children: [
                    Container(
                      width: 51,
                      height: 54,
                      decoration: BoxDecoration(color: _bg(a.color), borderRadius: BorderRadius.circular(17)),
                      child: Icon(_icon(a.icon), color: _fg(a.color)),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${a.label} · ${a.mins}', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.65, color: state.colors.strong)),
                          Text(a.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, height: 1.38)),
                          Text(a.desc, style: const TextStyle(fontSize: 11, height: 1.55, color: Color(0xFF91808E))),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Color(0xFFAF88A0)),
                  ],
                ),
              ),
            ),
          InkWell(
            onTap: () => showDangerSheet(context),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: const Color(0xFFFFF4F5), borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFFF4D5D9))),
              child: const Row(
                children: [
                  IconBox(icon: Icons.warning_amber_rounded, bg: Color(0xFFFFE6EB), color: Color(0xFFC25C68)),
                  SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Яаралтай анхаарах шинжүүд', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF9E4151))),
                        Text('Цус алдах, хүчтэй толгой өвдөх, хараа өөрчлөгдөх, хүүхдийн хөдөлгөөн багасахад хүлээж болохгүй.', style: TextStyle(fontSize: 11, height: 1.6, color: Color(0xFF945D66))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Мэдээлэл: ДЭМБ · ACOG · NHS · CDC. Эдгээр нь ерөнхий зөвлөгөө бөгөөд эмчийн хувийн зааврыг орлохгүй.', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, height: 1.7, color: Color(0xFFA18C9C))),
        ],
      ),
    ),
    );
  }

  Widget _badge(String t) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(color: const Color(0xFFFFF9FB), borderRadius: BorderRadius.circular(99), border: Border.all(color: const Color(0xFFF3DDE5))),
      child: Text(t, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF875778))),
    );
  }
}
