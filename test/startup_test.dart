import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mom_app/api.dart';

import 'support/app.dart';
import 'support/fake_api.dart';

void main() {
  setUpAll(loadFonts);

  group('Login', () {
    testWidgets('empty fields show their errors and send nothing', (t) async {
      final api = FakeApi(patient: mother());
      await startApp(t, api, savedLogin: false);
      await tapText(t, 'Нэвтрэх');
      expect(find.text('8 оронтой утасны дугаараа зөв оруулна уу.'), findsOneWidget);
      expect(find.text('Эмчээс авсан нууц үгээ оруулна уу.'), findsOneWidget);
      expect(api.calls, isEmpty);
    });

    testWidgets('a wrong password shows the answer of the server', (t) async {
      final api = FakeApi(patient: mother())..failure = ApiException(401, 'Нууц үг буруу байна.');
      await startApp(t, api, savedLogin: false);
      await t.enterText(find.byType(TextField).first, '99000000');
      await t.enterText(find.byType(TextField).last, 'wrong');
      await tapText(t, 'Нэвтрэх');
      expect(find.text('Нууц үг буруу байна.'), findsOneWidget);
      expect(await savedToken(), isNull);
    });

    testWidgets('a right password opens Home and saves the token', (t) async {
      final api = FakeApi(patient: mother());
      await startApp(t, api, savedLogin: false);
      await t.enterText(find.byType(TextField).first, '99000000');
      await t.enterText(find.byType(TextField).last, 'secret');
      await tapText(t, 'Нэвтрэх');
      expect(find.text('Сайн байна уу, Номин'), findsOneWidget);
      expect(api.bodies.single, {'phone': '99000000', 'password': 'secret'});
      expect(await savedToken(), 'new-token');
    });
  });

  group('Start with a saved login', () {
    for (final (name, failure, title) in [
      ('no connection', ApiException(0, 'x') as Object, 'Интернэт холболт алга'),
      ('a server error', ApiException(500, 'x') as Object, 'Сервертэй холбогдож чадсангүй'),
      ('an unexpected error', StateError('x') as Object, 'Сервертэй холбогдож чадсангүй'),
    ]) {
      testWidgets('$name keeps the token, and retrying opens Home', (t) async {
        final api = FakeApi(patient: mother())..failure = failure;
        await startApp(t, api);
        expect(find.text(title), findsOneWidget);
        expect(await savedToken(), 'saved');

        final gate = Completer<void>();
        api
          ..failure = null
          ..gate = gate.future;
        await t.tap(find.text('Дахин оролдох'));
        await t.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        gate.complete();
        await t.pumpAndSettle();
        expect(find.text('Сайн байна уу, Номин'), findsOneWidget);
        expect(await savedToken(), 'saved');
      });
    }

    for (final status in [401, 403]) {
      testWidgets('$status clears the token and shows Login', (t) async {
        await startApp(t, FakeApi(patient: mother())..failure = ApiException(status, 'x'));
        expect(find.text('Нэвтрэх'), findsOneWidget);
        expect(await savedToken(), isNull);
      });
    }

    testWidgets('Гарах on the offline screen clears the token', (t) async {
      await startApp(t, FakeApi(patient: mother())..failure = ApiException(0, 'x'));
      await tapText(t, 'Гарах');
      expect(find.text('Нэвтрэх'), findsOneWidget);
      expect(await savedToken(), isNull);
    });
  });
}
