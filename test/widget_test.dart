import 'package:flutter_test/flutter_test.dart';
import 'package:luna/main.dart';

void main() {
  testWidgets('Aplikacija prikazuje naziv Luna', (WidgetTester tester) async {
    await tester.pumpWidget(const LunaAplikacija());

    expect(find.text('Luna'), findsOneWidget);
  });
}