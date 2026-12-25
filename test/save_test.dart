import 'package:flutter_test/flutter_test.dart';
import 'package:mom_app/api.dart';
import 'package:mom_app/data/content.dart';
import 'package:mom_app/state/app_state.dart';

import 'support/app.dart';
import 'support/fake_api.dart';

void main() {
  setUpAll(loadFonts);

  group('Saved, but loading again fails', () {
    testWidgets('a form closes, says it is saved and shows the entry', (t) async {
      final api = FakeApi(patient: mother());
      final state = await startApp(t, api);
      state.setTab(MomTab.journal);
      await t.pumpAndSettle();
      await tapText(t, 'Даралт, жин нэмэх');
      await t.enterText(field('Дээд даралт'), '115');
      await t.enterText(field('Доод даралт'), '75');
      api.readFailure = ApiException(0, 'Серверт холбогдож чадсангүй.');
      await tapText(t, 'Хадгалах');

      expect(find.text('Хэмжилт хадгалагдлаа.'), findsOneWidget);
      expect(find.text('Серверт холбогдож чадсангүй.'), findsNothing);
      expect(find.text('Хадгалах'), findsNothing);
      expect(find.text('115/75'), findsOneWidget);
      expect(api.bodies, hasLength(1));
      expect(state.loggedIn, isTrue);
    });

    testWidgets('the checklist keeps the tick, and the next one does not erase it', (t) async {
      final api = FakeApi(patient: mother());
      final state = await startApp(t, api);
      state
        ..setTab(MomTab.tracker)
        ..setTrackView('plan');
      await t.pumpAndSettle();
      final step = nextProtocol(24);
      final [first, second, ...] = step.tasks;
      api.readFailure = ApiException(0, 'Серверт холбогдож чадсангүй.');
      await tapText(t, first.label);
      expect(find.text('Серверт холбогдож чадсангүй.'), findsNothing);
      await tapText(t, second.label);
      expect(api.bodies.last, {
        'protocolTasks': {'${step.index}:${first.id}': 'reported', '${step.index}:${second.id}': 'reported'},
      });
    });

    testWidgets('an unexpected answer also counts as saved', (t) async {
      final api = FakeApi(patient: mother());
      final state = await startApp(t, api);
      api.readFailure = StateError('x');
      expect(await state.setGender('boy'), isNull);
      expect(state.patient.gender, 'boy');
    });

    testWidgets('401 logs out', (t) async {
      final api = FakeApi(patient: mother());
      final state = await startApp(t, api);
      api.readFailure = ApiException(401, 'x');
      expect(await state.setGender('boy'), isNull);
      await t.pumpAndSettle();
      expect(state.loggedIn, isFalse);
      expect(find.text('Нэвтрэх'), findsOneWidget);
      expect(await savedToken(), isNull);
    });
  });

  testWidgets('a failed write and a failed refresh are still errors', (t) async {
    final api = FakeApi(patient: mother());
    final state = await startApp(t, api);
    api.failure = ApiException(500, 'Алдаа');
    expect(await state.setGender('boy'), 'Алдаа');
    expect(state.patient.gender, 'unknown');
    api
      ..failure = null
      ..readFailure = ApiException(0, 'Холболт алга');
    expect(await state.refreshPatient(), 'Холболт алга');
  });
}
