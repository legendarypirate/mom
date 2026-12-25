import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mom_app/main.dart';
import 'package:mom_app/screens/login_screen.dart';
import 'package:mom_app/state/app_state.dart';
import 'package:mom_app/theme/enkhekh_theme.dart';
import 'package:mom_app/widgets/baby_growth.dart';
import 'package:mom_app/widgets/petals.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/app.dart';
import 'support/fake_api.dart';

/// Pictures are decoded outside the test clock, which stands still meanwhile.
Future<void> loadPictures(WidgetTester t) async {
  for (var i = 0; i < 25; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
  }
}

/// Starts the app with animations on.
Future<AppState> startMoving(
  WidgetTester t, {
  FakeApi? api,
  Map<String, Object> saved = const {},
  Size size = const Size(390, 844),
  bool pictures = true,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  SharedPreferences.setMockInitialValues(saved);
  BabyGrowth.played = false;
  final state = AppState(api: api ?? FakeApi(patient: mother()));
  await t.pumpWidget(EnkhekhApp(key: UniqueKey(), state: state));
  if (pictures) {
    await loadPictures(t);
  } else {
    await t.pump();
    await t.pump();
  }
  return state;
}

Future<void> wait(WidgetTester t, double seconds) => t.pump(Duration(milliseconds: (seconds * 1000).round()));

Future<bool?> introSeen() async => (await SharedPreferences.getInstance()).getBool(introSeenKey);

final counting = find.text('долоо хоног');
final loginButton = find.text('Нэвтрэх').hitTestable();
final title = find.text('Тавтай морил, ээж ээ');

void main() {
  setUpAll(loadFonts);

  group('Opening', () {
    testWidgets('plays the first time and not the second', (t) async {
      await startMoving(t);
      expect(counting, findsNothing);
      await wait(t, 1.9);
      expect(counting, findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(loginButton, findsNothing);
      expect(await introSeen(), isNull);
      await wait(t, 1.5);
      expect(find.text('40'), findsOneWidget);
      await wait(t, 1.8);
      await t.pump();
      expect(counting, findsNothing);
      expect(loginButton, findsOneWidget);
      expect(await introSeen(), isTrue);

      await startMoving(t, saved: {introSeenKey: true}, pictures: false);
      await t.pump();
      expect(loginButton, findsOneWidget);
      for (var i = 0; i < 10; i++) {
        await wait(t, 0.3);
        expect(counting, findsNothing);
      }
    });

    testWidgets('a tap skips to the card', (t) async {
      await startMoving(t);
      await wait(t, 1);
      expect(counting, findsOneWidget);
      await t.tapAt(const Offset(195, 400));
      expect(await introSeen(), isTrue);
      await wait(t, 0.5);
      expect(counting, findsNothing);
      expect(loginButton, findsNothing);
      await wait(t, 1.1);
      await t.pump();
      expect(loginButton, findsOneWidget);
    });

    testWidgets('the fields cannot be used before the card is in place', (t) async {
      await startMoving(t);
      await wait(t, 4.8);
      await t.tap(field('Утасны дугаар'), warnIfMissed: false);
      await t.pump();
      expect(t.testTextInput.isVisible, isFalse);
      await wait(t, 0.4);
      await t.pump();
      await t.tap(field('Утасны дугаар'));
      await t.pump();
      expect(t.testTextInput.isVisible, isTrue);
    });

    testWidgets('without its pictures the login still opens', (t) async {
      await startMoving(t, pictures: false);
      await wait(t, 3.1);
      await t.pump();
      expect(loginButton, findsOneWidget);
    });

    testWidgets('a mother who is logged in never sees it', (t) async {
      await startMoving(t, saved: {tokenKey: 'saved'});
      expect(find.text('Сайн байна уу, Номин'), findsOneWidget);
      expect(await introSeen(), isNull);
    });
  });

  group('Login card', () {
    Future<Set<double>> positions(WidgetTester t) async {
      final seen = <double>{};
      for (var i = 0; i < 20; i++) {
        await wait(t, 0.15);
        seen.add(t.getTopLeft(title).dy);
      }
      return seen;
    }

    testWidgets('floats, and stands still while typing', (t) async {
      await startMoving(t, saved: {introSeenKey: true});
      expect((await positions(t)).length, greaterThan(5));
      await t.tap(field('Утасны дугаар'));
      for (var i = 0; i < 4; i++) {
        await wait(t, 1);
      }
      expect(await positions(t), hasLength(1));
      await t.enterText(field('Утасны дугаар'), '9900');
      expect(await positions(t), hasLength(1));
      FocusManager.instance.primaryFocus!.unfocus();
      await wait(t, 1);
      expect((await positions(t)).length, greaterThan(5));
    });

    testWidgets('stands still while the keyboard is open', (t) async {
      await startMoving(t, saved: {introSeenKey: true});
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      for (var i = 0; i < 4; i++) {
        await wait(t, 1);
      }
      expect(await positions(t), hasLength(1));
    });

    for (final (size, scale, keyboard) in [
      (const Size(320, 568), 1.0, 250.0),
      (const Size(320, 568), 1.3, 250.0),
      (const Size(390, 844), 1.3, 320.0),
    ]) {
      testWidgets('field, error and button can be reached: ${size.width.round()} wide, text $scale', (t) async {
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await startApp(t, FakeApi(), savedLogin: false);
        t.view.physicalSize = size;
        await t.pumpAndSettle();
        final bottom = size.height - keyboard;

        Future<void> check(String label, String error) async {
          final box = t.getRect(field(label));
          final text = t.getRect(find.text(error));
          expect(box.top, greaterThanOrEqualTo(0));
          expect(text.bottom, lessThanOrEqualTo(bottom));
        }

        await t.ensureVisible(find.text('Нэвтрэх'));
        await t.pumpAndSettle();
        await t.tap(loginButton);
        t.view.viewInsets = FakeViewPadding(bottom: keyboard);
        await t.pumpAndSettle();
        await check('Утасны дугаар', '8 оронтой утасны дугаараа зөв оруулна уу.');

        await t.enterText(field('Утасны дугаар'), '99000000');
        await t.testTextInput.receiveAction(TextInputAction.next);
        await t.pumpAndSettle();
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pumpAndSettle();
        await check('Нууц үг', 'Эмчээс авсан нууц үгээ оруулна уу.');

        await t.ensureVisible(find.text('Нэвтрэх'));
        await t.pumpAndSettle();
        expect(loginButton, findsOneWidget);
        expect(t.getRect(loginButton).bottom, lessThanOrEqualTo(bottom));
      });
    }
  });

  group('Baby animation', () {
    final label = find.text('3-р долоо хоног');
    final picture = find.byType(BabyGrowth);

    Future<AppState> open(WidgetTester t) async {
      final state = await startMoving(t, saved: {tokenKey: 'saved'});
      state.setTab(MomTab.tracker);
      await t.pump();
      await wait(t, 0.3);
      await loadPictures(t);
      await wait(t, 0.3);
      expect(label, findsOneWidget);
      return state;
    }

    testWidgets('does not run behind Нүүр', (t) async {
      await startMoving(t, saved: {tokenKey: 'saved'});
      await wait(t, 2);
      await loadPictures(t);
      expect(BabyGrowth.played, isFalse);
      expect(find.text('3-р долоо хоног', skipOffstage: false), findsNothing);
    });

    testWidgets('starts in Хяналт, ends by itself and plays only once', (t) async {
      final state = await open(t);
      expect(find.text('Тайлбар зураг. Бодит ЭХО биш.'), findsOneWidget);
      final below = t.getTopLeft(find.text('Тайлбар зураг. Бодит ЭХО биш.'));
      await wait(t, 7);
      expect(find.text('Удахгүй уулзъя!'), findsOneWidget);
      expect(find.text('40-р долоо хоног'), findsOneWidget);
      await wait(t, 2.2);
      await t.pump();
      expect(find.text('Удахгүй уулзъя!'), findsNothing);
      expect(t.getTopLeft(find.text('Тайлбар зураг. Бодит ЭХО биш.')), below);

      state.setTab(MomTab.home);
      await wait(t, 1);
      state.setTab(MomTab.tracker);
      await wait(t, 1);
      await loadPictures(t);
      await wait(t, 0.3);
      expect(label, findsNothing);
    });

    testWidgets('a tap stops it and another tap plays it again', (t) async {
      await open(t);
      await t.tap(picture);
      await t.pump();
      expect(label, findsNothing);
      await wait(t, 1);
      expect(label, findsNothing);
      await t.tap(picture);
      await loadPictures(t);
      await wait(t, 0.3);
      expect(label, findsOneWidget);
    });

    final stops = <String, Future<void> Function(WidgetTester, AppState)>{
      'another week': (t, s) => t.tap(find.byTooltip('Дараагийн долоо хоног')),
      'the inner tab': (t, s) => t.tap(find.text('Ээж')),
      'the main tab': (t, s) => t.tap(find.text('Профайл').last),
      'the week picker': (t, s) => t.tap(find.text('24-р долоо хоног')),
      'the background': (t, s) async {
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        addTearDown(() => t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
      },
    };
    for (final MapEntry(key: name, value: stop) in stops.entries) {
      testWidgets('stops at once for $name', (t) async {
        final state = await open(t);
        await stop(t, state);
        await t.pump();
        await t.pump();
        expect(find.text('3-р долоо хоног', skipOffstage: false), findsNothing);
      });
    }

    testWidgets('never plays over another week', (t) async {
      final state = await open(t);
      state.setPreviewWeek(30);
      await t.pump();
      await t.tap(picture);
      await loadPictures(t);
      await wait(t, 0.3);
      expect(label, findsNothing);
      expect(find.text('30-р долоо хоног'), findsOneWidget);
    });

    testWidgets('week 1 has the note under the picture too', (t) async {
      final state = await startApp(t, FakeApi(patient: mother(week: 1)));
      state.setTab(MomTab.tracker);
      await t.pumpAndSettle();
      expect(find.text('Тайлбар зураг. Бодит ЭХО биш.'), findsOneWidget);
    });

    testWidgets('the picture has a name for screen readers', (t) async {
      final handle = t.ensureSemantics();
      await open(t);
      expect(find.bySemanticsLabel('Хүүхдийн өсөлтийг үзэх'), findsOneWidget);
      expect(find.bySemanticsLabel('3-р долоо хоног'), findsNothing);
      handle.dispose();
    });
  });

  group('Petals', () {
    testWidgets('go on when the data changes', (t) async {
      final state = await startMoving(t, saved: {tokenKey: 'saved'});
      final before = t.state(find.byType(Petals));
      expect(t.binding.hasScheduledFrame, isTrue);
      state.setTab(MomTab.visits);
      await wait(t, 0.1);
      expect(t.state(find.byType(Petals)), same(before));
    });
  });

  group('With animations off', () {
    testWidgets('nothing moves on the pages', (t) async {
      BabyGrowth.played = false;
      final state = await startApp(t, FakeApi(patient: mother()));
      expect(t.binding.hasScheduledFrame, isFalse);
      state.setTab(MomTab.tracker);
      await t.pumpAndSettle();
      await loadPictures(t);
      await wait(t, 1);
      expect(BabyGrowth.played, isFalse);
      expect(t.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('the login is in its final state at once', (t) async {
      await startApp(t, FakeApi(), savedLogin: false, height: 844);
      expect(counting, findsNothing);
      expect(loginButton, findsOneWidget);
      final place = t.getTopLeft(title);
      await wait(t, 1);
      expect(t.getTopLeft(title), place);
      expect(t.binding.hasScheduledFrame, isFalse);
    });
  });

  group('Blue theme', () {
    final other = {EnkhekhColors.pink.ink, EnkhekhColors.pink.sub, EnkhekhColors.pink.strong, const Color(0xFF342A3A)};

    void onlyBlueText(WidgetTester t) {
      for (final text in t.widgetList<RichText>(find.byType(RichText))) {
        expect(other, isNot(contains(text.text.style?.color)), reason: text.text.toPlainText());
      }
    }

    Color? color(WidgetTester t, String text) =>
        t.widget<RichText>(find.descendant(of: find.text(text).last, matching: find.byType(RichText))).text.style?.color;

    testWidgets('has navy text on all pages, pop-ups and pickers', (t) async {
      final state = await startApp(t, FakeApi(patient: mother(more: {'gender': 'boy'})));
      expect(color(t, 'Сайн байна уу, Номин'), EnkhekhColors.blue.ink);
      for (final tab in MomTab.values) {
        state.setTab(tab);
        await t.pumpAndSettle();
        onlyBlueText(t);
      }
      state.setTab(MomTab.home);
      await t.pumpAndSettle();
      await tapText(t, 'Даралт, жин');
      expect(color(t, 'Дээд даралт'), EnkhekhColors.blue.ink);
      onlyBlueText(t);
      await tapText(t, 'Өнөөдөр');
      expect(find.text('Огноо сонгох'), findsOneWidget);
      onlyBlueText(t);
      final theme = EnkhekhColors.blue.material();
      expect(theme.datePickerTheme.backgroundColor!.a, 1);
      expect(theme.snackBarTheme.backgroundColor, EnkhekhColors.blue.ink);
    });
  });
}
