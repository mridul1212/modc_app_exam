import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:modc_project/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Login screen loads after entry check', (WidgetTester tester) async {
    await tester.pumpWidget(const McqExamApp());
    await tester.pumpAndSettle();

    expect(find.text('MODC EXAM'), findsOneWidget);
    expect(find.text('লগইন করুন ও পরীক্ষা শুরু করুন'), findsOneWidget);
  });
}
