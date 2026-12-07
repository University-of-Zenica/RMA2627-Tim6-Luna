import 'package:flutter_test/flutter_test.dart';
import 'package:luna/main.dart';

void main() {
  testWidgets('Splash prelazi na dobrodošlicu', (WidgetTester tester) async {
    await tester.pumpWidget(const LunaAplikacija());

    expect(find.text('Luna'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Započni'), findsOneWidget);
  });
}