import 'package:flutter/foundation.dart';

const String _zadanaAdresa = String.fromEnvironment('API_URL');

/// Adresa backenda. Bira se sama prema platformi:
/// - Android emulator: 10.0.2.2 (posebna adresa računara)
/// - Pravi telefon: flutter run --dart-define=API_URL=http://<IP-računara>:3000
///   (ili USB kabl i "adb reverse tcp:3000 tcp:3000" pa API_URL=http://localhost:3000)
String get adresaServera {
  if (_zadanaAdresa.isNotEmpty) return _zadanaAdresa;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000';
  }
  return 'http://localhost:3000';
}