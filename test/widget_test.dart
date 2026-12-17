import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luna/core/postavke_provider.dart';
import 'package:luna/core/theme/theme_provider.dart';
import 'package:luna/features/autentifikacija/auth_provider.dart';
import 'package:luna/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Splash prelazi na dobrodošlicu kad nema prijave',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});

    final themeProvider = ThemeProvider();
    await themeProvider.ucitajPostavke();
    final postavkeProvider = PostavkeProvider();
    await postavkeProvider.ucitajPostavke();
    final authProvider = AuthProvider();
    await authProvider.ucitajSesiju();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider.value(value: postavkeProvider),
          ChangeNotifierProvider.value(value: authProvider),
        ],
        child: const LunaAplikacija(),
      ),
    );

    expect(find.text('Luna'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Započni'), findsOneWidget);
  });
}