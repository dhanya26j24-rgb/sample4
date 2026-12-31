import 'package:flutter_test/flutter_test.dart';
import 'package:scheduva/main.dart';

void main() {
  testWidgets('Home screen displays Scheduva title', (WidgetTester tester) async {
    await tester.pumpWidget(const ScheduvaApp());
    await tester.pumpAndSettle();

    expect(find.text('Scheduva'), findsOneWidget);
    expect(find.text("Today's Schedule"), findsOneWidget);
  });
}
