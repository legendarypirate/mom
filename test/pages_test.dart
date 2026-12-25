import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mom_app/data/content.dart';
import 'package:mom_app/screens/sheets.dart';
import 'package:mom_app/state/app_state.dart';
import 'package:mom_app/utils/dates.dart';

import 'support/app.dart';
import 'support/fake_api.dart';

void main() {
  setUpAll(loadFonts);

  group('Home', () {
    testWidgets('shows only what there is', (t) async {
      await startApp(t, FakeApi(patient: mother()));
      expect(find.text('24'), findsOneWidget);
      expect(find.text('Эмчээс шинэ заавар ирлээ'), findsNothing);
      expect(find.text('Дүүргийн эмнэлэгт үзүүлэх шаардлагатай'), findsNothing);
      expect(find.text('Маргааш'), findsNothing);
    });

    testWidgets('shows unread visits, the appointment and the referral', (t) async {
      final state = await startApp(
        t,
        FakeApi(
          patient: mother(more: {
            'visits': [
              {'id': 'v1', 'date': day(-5), 'title': 'Үзлэг', 'advice': 'Зөвлөгөө', 'ack': false},
            ],
            'appointments': [
              {'id': 'a1', 'date': day(1), 'time': '10:30', 'title': 'Хяналт', 'place': 'Төв', 'status': 'planned'},
            ],
            'referrals': [
              {'id': 'r1', 'createdOn': day(-2), 'dueDate': day(9), 'status': 'pending', 'reason': 'Шалтгаан'},
            ],
          }),
        ),
      );
      expect(find.text('Маргааш'), findsOneWidget);
      await tapText(t, 'Дүүргийн эмнэлэгт үзүүлэх шаардлагатай');
      expect(find.text('Шалтгаан'), findsNWidgets(2));
      await tapText(t, 'Ойлголоо');
      await tapText(t, 'Эмчээс шинэ заавар ирлээ');
      expect(state.tab, MomTab.visits);
      expect(find.text('Шинэ заавар'), findsOneWidget);
    });

    testWidgets('103 opens the dialer, and shows the number when that fails', (t) async {
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final opened = <Object?>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'launch') opened.add((call.arguments as Map)['url']);
        return false;
      });
      addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
      await startApp(t, FakeApi(patient: mother()));
      await tapText(t, '103 залгах');
      expect(opened, ['tel:103']);
      expect(find.text('103 дугаарт залгана уу.'), findsOneWidget);
    });

    testWidgets('the danger sheet lists every sign in full', (t) async {
      await startApp(t, FakeApi(patient: mother()));
      await tapText(t, 'Аюулын шинж');
      expect(dangerSigns, hasLength(6));
      for (final (title, detail) in dangerSigns) {
        expect(find.text(title), findsOneWidget);
        expect(find.text(detail), findsOneWidget);
      }
    });
  });

  for (final week in [1, 24, 41]) {
    testWidgets('Tracker in week $week', (t) async {
      final state = await startApp(t, FakeApi(patient: mother(week: week)));
      state.setTab(MomTab.tracker);
      await t.pumpAndSettle();
      expect(find.text('$week-р долоо хоног'), findsOneWidget);
      expect(find.text('Та одоо энд байна'), findsOneWidget);
      expect(find.text(weekInfoFor(week).baby), findsOneWidget);
      expect(find.text(safetyNote(week)), findsOneWidget);
      await tapText(t, 'Ээж');
      expect(find.text(weekInfoFor(week).body), findsOneWidget);
      await tapText(t, 'Бэлтгэл');
      expect(find.text(nextProtocol(week).title), findsOneWidget);

      await tapText(t, '$week-р долоо хоног');
      await tapText(t, '30');
      expect(find.text('30-р долоо хоног'), findsOneWidget);
      await tapText(t, 'Одоо руу буцах');
      expect(find.text('$week-р долоо хоног'), findsOneWidget);
    });
  }

  testWidgets('ticking a task saves it and keeps the week that is shown', (t) async {
    final api = FakeApi(patient: mother());
    final state = await startApp(t, api);
    state
      ..setTab(MomTab.tracker)
      ..setTrackView('plan')
      ..setPreviewWeek(36);
    await t.pumpAndSettle();
    final step = nextProtocol(36);
    await tapText(t, step.tasks.first.label);
    expect(api.bodies.single, {
      'protocolTasks': {'${step.index}:${step.tasks.first.id}': 'reported'},
    });
    expect(find.text('36-р долоо хоног'), findsOneWidget);
  });

  testWidgets('Visits: calendar, day list and confirming a visit', (t) async {
    final api = FakeApi(
      patient: mother(more: {
        'visits': [
          {'id': 'v1', 'date': day(0), 'title': 'Өнөөдрийн үзлэг', 'advice': 'Зөвлөгөө', 'fhr': '140', 'ack': false},
        ],
        'kicks': [
          {'date': day(0), 'time': '09:15', 'count': 7, 'note': ''},
        ],
      }),
    );
    final state = await startApp(t, api);
    state.setTab(MomTab.visits);
    await t.pumpAndSettle();
    expect(find.text('Удахгүй болох үзлэг алга'), findsOneWidget);
    expect(find.text('Хөдөлгөөн · 09:15 · 7 удаа'), findsOneWidget);
    expect(find.text('Үзлэгтээ бэлдэх'), findsNothing);

    await t.tap(find.byTooltip('Дараагийн сар'));
    await t.pumpAndSettle();
    final now = DateTime.now();
    expect(find.text(monthGroup(isoDate(DateTime(now.year, now.month + 1)))), findsOneWidget);
    await tapText(t, monthGroup(isoDate(DateTime(now.year, now.month + 1))));
    expect(find.text(monthGroup(todayIso())), findsOneWidget);

    await tapText(t, 'Өнөөдрийн үзлэг');
    expect(find.text('140 /мин'), findsOneWidget);
    expect(find.text('Эм'), findsNothing);
    await tapText(t, 'Заавартай танилцлаа');
    expect(api.calls, contains('PATCH /api/patients/EH-1/visits/v1'));
    await tapText(t, 'Өмнөх');
    expect(find.text('Танилцсан'), findsOneWidget);
  });

  testWidgets('a short Journal can be pulled down to refresh', (t) async {
    final api = FakeApi(patient: mother());
    final state = await startApp(t, api, height: 844);
    state.setTab(MomTab.journal);
    await t.pumpAndSettle();
    expect(find.text('Хэмжилт хараахан алга.'), findsOneWidget);
    api.calls.clear();
    await t.fling(find.text('Хэмжилт хараахан алга.'), const Offset(0, 400), 1000);
    await t.pumpAndSettle();
    expect(api.calls, ['GET /api/patients/EH-1']);
  });

  testWidgets('Profile: gender is saved only with the button, logout asks first', (t) async {
    final api = FakeApi(patient: mother());
    final state = await startApp(t, api);
    state.setTab(MomTab.settings);
    await t.pumpAndSettle();
    expect(find.text('99000000'), findsOneWidget);
    expect(find.text('Эмнэлэг'), findsNothing);

    await tapText(t, 'Хүүхдийн хүйс');
    await tapText(t, 'Хүү');
    expect(api.bodies, isEmpty);
    await tapText(t, 'Хадгалах');
    expect(api.bodies.single, {'gender': 'boy'});
    expect(find.text('Хүү'), findsOneWidget);

    await tapText(t, 'Гарах');
    await tapText(t, 'Болих');
    expect(state.loggedIn, isTrue);
    await tapText(t, 'Гарах');
    await t.tap(find.widgetWithText(TextButton, 'Гарах'));
    await t.pumpAndSettle();
    expect(state.loggedIn, isFalse);
    expect(await savedToken(), isNull);
  });

  testWidgets('Tips: categories, article and source link', (t) async {
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final opened = <Object?>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') opened.add((call.arguments as Map)['url']);
      return true;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await startApp(t, FakeApi(patient: mother()));
    await tapText(t, 'Ээжийн зөвлөгөө');
    for (final tip in weeklyHighlights(24)) {
      expect(find.text(tip), findsOneWidget);
    }
    await t.ensureVisible(find.text('Хооллолт'));
    await t.pumpAndSettle();
    await tapText(t, 'Хооллолт');
    for (final a in filteredArticles('food', 2)) {
      expect(find.text(a.title), findsOneWidget);
    }
    expect(find.text('Өдөр бүрийн 3 жижиг дадал'), findsNothing);

    final article = filteredArticles('food', 2).first;
    await tapText(t, article.title);
    for (final text in [...article.points, article.keyNote]) {
      expect(find.text(text), findsOneWidget);
    }
    await tapText(t, 'Эх сурвалж: ${article.source}');
    expect(opened, [article.url]);
  });

  testWidgets('preparation tasks can be ticked, and Profile refreshes', (t) async {
    final api = FakeApi(
      patient: mother(more: {
        'tasks': [
          {'id': 't1', 'label': 'Асуух зүйлээ бичих', 'done': false},
        ],
      }),
    );
    final state = await startApp(t, api);
    state.setTab(MomTab.visits);
    await t.pumpAndSettle();
    await tapText(t, 'Асуух зүйлээ бичих');
    expect(api.calls, contains('PATCH /api/patients/EH-1/tasks/t1'));
    expect(api.bodies.single, {'done': true});

    state.setTab(MomTab.settings);
    await t.pumpAndSettle();
    api.calls.clear();
    await tapText(t, 'Мэдээлэл шинэчлэх');
    expect(api.calls, ['GET /api/patients/EH-1']);
    expect(find.text('Мэдээлэл шинэчлэгдлээ.'), findsOneWidget);
  });

  for (final (name, status, due, title) in [
    ('waiting', 'pending', 5, 'Дүүргийн эмнэлэгт очиж үзүүлэх шаардлагатай'),
    ('overdue', 'pending', -5, 'Хугацаа хэтэрсэн — эргэн холбогдоорой'),
    ('completed', 'completed', -5, 'Дүүргийн үзлэгт хамрагдсан'),
  ]) {
    testWidgets('Referral sheet when $name', (t) async {
      final state = await startApp(
        t,
        FakeApi(
          patient: mother(more: {
            'referrals': [
              {'id': 'r1', 'createdOn': day(-9), 'dueDate': day(due), 'status': status, 'reason': 'Шалтгаан'},
            ],
          }),
        ),
      );
      showReferralSheet(t.element(find.text('Сайн байна уу, Номин')), state.patient.latestReferral()!);
      await t.pumpAndSettle();
      expect(find.text(title), findsWidgets);
    });
  }
}
