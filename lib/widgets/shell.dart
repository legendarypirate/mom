import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../screens/journal_screen.dart';
import '../screens/questions_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/tracker_screen.dart';
import '../screens/visits_screen.dart';
import '../state/app_state.dart';

class MomShell extends StatelessWidget {
  const MomShell({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final unread = state.patient.unreadVisits();
    final qUnread = state.patient.unreadAnswers();
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [state.colors.soft, const Color(0xFFFFFAFD), const Color(0xFFFFFAFF)],
            stops: const [0, 0.45, 1],
          ),
        ),
        child: SafeArea(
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
      ),
      floatingActionButton: state.tab == MomTab.home
          ? Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FloatingActionButton.extended(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ListenableBuilder(listenable: state, builder: (_, _) => QuestionsScreen(state: state)))),
                backgroundColor: Colors.white,
                foregroundColor: state.colors.strong,
                elevation: 6,
                shape: StadiumBorder(side: BorderSide(color: state.colors.line)),
                label: Row(
                  children: [
                    const Text('Эмчид асуух', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                    if (qUnread > 0) ...[
                      const SizedBox(width: 7),
                      Container(
                        width: 18,
                        height: 18,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(color: Color(0xFFE14D77), shape: BoxShape.circle),
                        child: Text('$qUnread', style: const TextStyle(color: Colors.white, fontSize: 10)),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : null,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xF8FFFFFF),
          border: Border(top: BorderSide(color: state.colors.line)),
          boxShadow: const [BoxShadow(color: Color(0x0B40243C), blurRadius: 28, offset: Offset(0, -8))],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 76,
            child: Row(
              children: [
                _tab(MomTab.home, Icons.home_outlined, Icons.home, 'Нүүр'),
                _tab(MomTab.tracker, Icons.monitor_heart_outlined, Icons.monitor_heart, 'Хяналт'),
                _tab(MomTab.visits, Icons.assignment_outlined, Icons.assignment, 'Үзлэг', badge: unread > 0),
                _tab(MomTab.journal, Icons.show_chart, Icons.show_chart, 'Тэмдэглэл'),
                _tab(MomTab.settings, Icons.person_outline, Icons.person, 'Профайл'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(MomTab tab, IconData icon, IconData activeIcon, String label, {bool badge = false}) {
    final selected = state.tab == tab;
    return Expanded(
      child: InkWell(
        onTap: () => state.setTab(tab),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 31,
                  constraints: const BoxConstraints(minWidth: 43),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? state.colors.soft : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(selected ? activeIcon : icon, size: 21, color: selected ? state.colors.strong : const Color(0xFFAA9CA9)),
                ),
                if (badge)
                  Positioned(
                    right: 6,
                    top: 4,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: const Color(0xFFEB7892), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: selected ? state.colors.strong : const Color(0xFFAA9CA9))),
          ],
        ),
      ),
    );
  }
}
