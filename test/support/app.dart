import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mom_app/main.dart';
import 'package:mom_app/state/app_state.dart';
import 'package:mom_app/utils/dates.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';

const tokenKey = 'enkhekh_mom_token_v1';

/// A date counted from today, as the server writes it.
String day(int fromToday) => isoDate(shiftDays(DateTime.now(), fromToday));

/// A made-up mother in the given week. The lists start empty.
Map<String, dynamic> mother({int week = 24, Map<String, dynamic> more = const {}}) => {
      'id': 'p1',
      'code': 'EH-1',
      'name': 'Номин',
      'lmp': day(-week * 7 - 3),
      'gender': 'unknown',
      'phone': '99000000',
      ...more,
    };

/// The real font, because the test font is much wider and would not fit.
Future<void> loadFonts() async {
  final loader = FontLoader('Nunito');
  for (final weight in ['Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/Nunito-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Starts the app on a tall screen, so that a whole page is built. Animations
/// are off, because the petals never end and `pumpAndSettle` would wait forever.
Future<AppState> startApp(WidgetTester tester, FakeApi api, {bool savedLogin = true, double height = 3000}) async {
  tester.view.physicalSize = Size(390, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  SharedPreferences.setMockInitialValues(savedLogin ? {tokenKey: 'saved'} : {});
  final state = AppState(api: api);
  await tester.pumpWidget(EnkhekhApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).hitTestable().last);
  await tester.pumpAndSettle();
}

/// The text field under the label.
Finder field(String label) => find.descendant(
      of: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label),
      matching: find.byType(TextField),
    );

Future<String?> savedToken() async => (await SharedPreferences.getInstance()).getString(tokenKey);
