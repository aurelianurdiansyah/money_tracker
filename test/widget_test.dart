
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/main.dart';

void main() {
  testWidgets('Money Tracker app test', (WidgetTester tester) async {
    await tester.pumpWidget(const MoneyTrackerApp());

    expect(find.byType(MoneyTrackerApp), findsOneWidget);
  });
}
