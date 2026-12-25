import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../screens/journal_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/tracker_screen.dart';
import '../screens/visits_screen.dart';
import '../state/app_state.dart';
import '../theme/enkhekh_theme.dart';
import 'common.dart';

class MomShell extends StatelessWidget {
  const MomShell({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return PageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: state.tab.index,
            children: [
              HomeScreen(state: state),
              TrackerScreen(state: state),
              VisitsScreen(state: state),
              JournalScreen(state: state),
              SettingsScreen(state: state),
            ],
          ),
        ),
        bottomNavigationBar: _BottomMenu(state: state),
      ),
    );
  }
}

class _BottomMenu extends StatelessWidget {
  const _BottomMenu({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.viewPaddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(4, 8, 4, safe > 20 ? safe : 20),
      decoration: BoxDecoration(
        color: context.colors.nav,
        border: Border(top: BorderSide(color: context.colors.track)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _tab(context, MomTab.home, Icons.home_outlined, 'Нүүр'),
          _tab(context, MomTab.tracker, Icons.favorite_border_rounded, 'Хяналт'),
          _tab(context, MomTab.visits, Icons.calendar_today_outlined, 'Үзлэг', dot: state.patient.unreadVisits() > 0),
          _tab(context, MomTab.journal, Icons.edit_outlined, 'Тэмдэглэл'),
          _tab(context, MomTab.settings, Icons.person_outline_rounded, 'Профайл'),
        ],
      ),
    );
  }

  Widget _tab(BuildContext context, MomTab tab, IconData icon, String label, {bool dot = false}) {
    final c = context.colors;
    final selected = state.tab == tab;
    final color = selected ? c.strong : context.colors.sub;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        hint: dot ? 'Шинэ заавар' : null,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => state.setTab(tab),
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 52,
                        height: 30,
                        decoration: BoxDecoration(color: selected ? c.tile : null, borderRadius: BorderRadius.circular(12)),
                        child: Icon(icon, size: icon == Icons.calendar_today_outlined ? 20 : 24, color: color),
                      ),
                      if (dot)
                        Positioned(
                          right: 10,
                          top: 2,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: EnkhekhColors.danger,
                              shape: BoxShape.circle,
                              border: Border.all(color: EnkhekhColors.paper, width: 1.5),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: nunito(13, 18, 700, color))),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
