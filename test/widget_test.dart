import 'package:flutter_test/flutter_test.dart';
import 'package:luna/core/theme/theme_provider.dart';
import 'package:luna/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Splash prelazi na dobrodošlicu', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final themeProvider = ThemeProvider();
    await themeProvider.ucitajPostavke();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themeProvider,
        child: const LunaAplikacija(),
      ),
    );

    expect(find.text('Luna'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Započni'), findsOneWidget);
  });
}