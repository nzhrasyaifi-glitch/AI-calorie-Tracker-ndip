import 'package:flutter_test/flutter_test.dart';
import 'package:ai_calorie_tracker/main.dart';

void main() {
  testWidgets('Splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(AICalorieTrackerApp());

    expect(find.text('AI Calorie Tracker'), findsOneWidget);
    expect(find.text('Mulai Sekarang'), findsOneWidget);
  });
}