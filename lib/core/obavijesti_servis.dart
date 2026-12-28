import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class ObavijestiServis {
  ObavijestiServis._();

  static final ObavijestiServis instanca = ObavijestiServis._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _inicijalizovan = false;

  static const String _kanalId = 'luna_obavijesti';
  static const String _kanalNaziv = 'Luna obavijesti';
  static const String _kanalOpis = 'Podsjetnici za ciklus, terapiju i preglede';

  // Fiksni ID-jevi za glavne obavijesti
  static const int idMenstruacija = 1001;
  static const int idPlodniDani = 1002;
  static const int idDnevniUnos = 1003;
  static const int idProbna = 9999;

  Future<void> inicijalizuj() async {
    if (_inicijalizovan) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Sarajevo'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(settings: initSettings);
    _inicijalizovan = true;
  }

  Future<bool> zatraziDozvolu() async {
    await inicijalizuj();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl == null) return false;
    final odobreno = await androidImpl.requestNotificationsPermission();
    return odobreno ?? false;
  }

  NotificationDetails _detalji() {
    const androidDetalji = AndroidNotificationDetails(
      _kanalId,
      _kanalNaziv,
      channelDescription: _kanalOpis,
      importance: Importance.high,
      priority: Priority.high,
    );
    return const NotificationDetails(android: androidDetalji);
  }

  /// Zakaži jednokratnu obavijest za tačan datum i vrijeme.
  Future<void> zakazi({
    required int id,
    required String naslov,
    required String tijelo,
    required DateTime datumVrijeme,
    DateTimeComponents? ponavljanje,
  }) async {
    await inicijalizuj();

    final sada = DateTime.now();
    if (datumVrijeme.isBefore(sada) && ponavljanje == null) {
      return;
    }

    final zakazano = tz.TZDateTime.from(datumVrijeme, tz.local);

    await _plugin.zonedSchedule(
      id: id,
      title: naslov,
      body: tijelo,
      scheduledDate: zakazano,
      notificationDetails: _detalji(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: ponavljanje,
    );
  }

  /// Zakaži probnu obavijest za 10 sekundi (za demo na odbrani).
  Future<void> posaljiProbnu({
    required String naslov,
    required String tijelo,
  }) async {
    await zatraziDozvolu();
    final vrijeme = DateTime.now().add(const Duration(seconds: 10));
    await zakazi(
      id: idProbna,
      naslov: naslov,
      tijelo: tijelo,
      datumVrijeme: vrijeme,
    );
  }

  Future<void> otkazi(int id) async {
    await inicijalizuj();
    await _plugin.cancel(id: id);
  }

  Future<void> otkaziSve() async {
    await inicijalizuj();
    await _plugin.cancelAll();
  }
}