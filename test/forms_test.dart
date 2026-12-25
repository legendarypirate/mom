import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mom_app/api.dart';

import 'support/app.dart';
import 'support/fake_api.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('Pressure and weight', (t) async {
    final api = FakeApi(patient: mother());
    await startApp(t, api);
    await tapText(t, 'Даралт, жин');
    expect(find.textContaining('160/110 ба түүнээс дээш бол яаралтай'), findsOneWidget);

    await tapText(t, 'Хадгалах');
    expect(find.text('Даралт эсвэл жингийн аль нэгийг оруулна уу.'), findsOneWidget);

    await t.enterText(field('Дээд даралт'), '115');
    await tapText(t, 'Хадгалах');
    expect(find.text('Дээд, доод даралтыг хоёуланг нь оруулна уу.'), findsOneWidget);
    expect(api.bodies, isEmpty);

    await t.enterText(field('Доод даралт'), '75');
    await t.enterText(field('Жин'), '64,5');
    await tapText(t, 'Хадгалах');
    expect(api.bodies.single, {'date': day(0), 'bp': '115/75', 'weight': '64.5', 'note': ''});
    expect(find.text('Хэмжилт хадгалагдлаа.'), findsOneWidget);
  });

  testWidgets('the weight alone is enough', (t) async {
    final api = FakeApi(patient: mother());
    await startApp(t, api);
    await tapText(t, 'Даралт, жин');
    await t.enterText(field('Жин'), '64');
    await tapText(t, 'Хадгалах');
    expect(api.bodies.single, {'date': day(0), 'bp': '', 'weight': '64', 'note': ''});
  });

  testWidgets('an error stays in the sheet, and saving runs once', (t) async {
    final api = FakeApi(patient: mother());
    await startApp(t, api);
    await tapText(t, 'Даралт, жин');
    await t.enterText(field('Жин'), '64');
    final gate = Completer<void>();
    api
      ..gate = gate.future
      ..failure = ApiException(0, 'Серверт холбогдож чадсангүй.');
    final button = find.widgetWithText(TextButton, 'Хадгалах');
    final at = t.getCenter(button);
    await t.tapAt(at);
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.tapAt(at);
    await t.pump();
    gate.complete();
    await t.pumpAndSettle();
    expect(api.bodies, hasLength(1));
    expect(find.text('Серверт холбогдож чадсангүй.'), findsOneWidget);
    expect(t.widget<TextField>(field('Жин')).controller!.text, '64');
  });

  testWidgets('the date is picked, not typed', (t) async {
    await startApp(t, FakeApi(patient: mother()), height: 844);
    await tapText(t, 'Даралт, жин');
    await tapText(t, 'Өнөөдөр');
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tapText(t, 'Сонгох');
    expect(find.text('Өнөөдөр'), findsOneWidget);
  });

  for (final (label, value) in [
    ('Сайн, тайван', 'Сайн, тайван'),
    ('Бага зэрэг ядарсан', 'Ядарсан'),
    ('Санаа зовсон, түгшүүртэй', 'Түгшүүртэй'),
    ('Дотор муухайрсан', 'Дотор муухайрсан'),
    ('Өвдөлт, зовуурьтай', 'Өвдөлт / зовуурьтай'),
    ('Бусад', 'Бусад'),
  ]) {
    testWidgets('Mood "$label" sends "$value" without a note', (t) async {
      final api = FakeApi(patient: mother());
      await startApp(t, api);
      await tapText(t, 'Мэдрэмж');
      await tapText(t, label);
      await tapText(t, 'Хадгалах');
      expect(api.bodies.single, {'date': day(0), 'mood': value, 'note': ''});
    });
  }

  testWidgets('Movements start at 0, never go below, and need more than 0', (t) async {
    final api = FakeApi(patient: mother());
    await startApp(t, api);
    await tapText(t, 'Хөдөлгөөн');
    expect(find.text('0'), findsOneWidget);
    await t.tap(find.byTooltip('Хасах'));
    await t.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
    await tapText(t, 'Хадгалах');
    expect(find.text('Хөдөлгөөний тоо оруулна уу.'), findsOneWidget);
    expect(api.bodies, isEmpty);

    await t.enterText(field('Хөдөлгөөний тоо'), '5');
    await t.pump();
    await t.tap(find.byTooltip('Нэмэх'));
    await t.pumpAndSettle();
    await tapText(t, 'Хадгалах');
    final body = api.bodies.single! as Map;
    expect(body['count'], 6);
    expect(body['date'], day(0));
    expect(body['time'], matches(r'^\d\d:\d\d$'));
  });

  testWidgets('Questions: 8 characters at least, then sent; a new answer is marked as seen', (t) async {
    final api = FakeApi(
      patient: mother(more: {
        'questions': [
          {'id': 'q1', 'category': 'Бусад', 'text': 'Миний асуулт энд', 'createdAt': '${day(-1)}T03:00:00Z', 'status': 'answered', 'reply': 'Хариу'},
        ],
      }),
    );
    await startApp(t, api);
    await tapText(t, 'Эмчээс асуух');
    await tapText(t, 'Асуулт бичих');
    await t.enterText(field('Асуулт'), 'Богино');
    await tapText(t, 'Илгээх');
    expect(find.text('Асуултаа 8–1500 тэмдэгтээр бичнэ үү.'), findsOneWidget);
    expect(api.bodies, isEmpty);
    await tapText(t, 'Эм, витамин');
    await t.enterText(field('Асуулт'), 'Витамин уух уу?');
    await tapText(t, 'Илгээх');
    expect(api.bodies.single, {'category': 'Эм, витамин', 'text': 'Витамин уух уу?'});

    expect(find.text('Шинэ хариу'), findsOneWidget);
    await tapText(t, 'Миний асуулт энд');
    expect(find.text('Хариу'), findsOneWidget);
    expect(api.calls, contains('POST /api/patients/EH-1/questions/q1/seen'));
  });
}
