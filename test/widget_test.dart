import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mom_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Login screen shows the Эхчүүд name', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const EnkhekhApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.textContaining('Тавтай морил'), findsOneWidget);
    expect(find.text('Эхчүүд'), findsOneWidget);
    expect(find.text('Нэвтрэх'), findsOneWidget);
  });
}
