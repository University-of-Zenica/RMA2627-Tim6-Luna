import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme/luna_boje.dart';
import '../../core/utils/datum_pomocnik.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_kartica.dart';
import '../../data/modeli/ciklus.dart';
import 'kalendar_provider.dart';

class KalendarEkran extends StatefulWidget {
  const KalendarEkran({super.key});

  @override
  State<KalendarEkran> createState() => _KalendarEkranState();
}

class _KalendarEkranState extends State<KalendarEkran> {
  final DateFormat _formatDatuma = DateFormat('d. MMM yyyy', 'bs');

  DateTime _fokusiraniDan = DateTime.now();
  DateTime _odabraniDan = DatumPomocnik.samoDatum(DateTime.now());

  Future<void> _naPritisakDugmeta(KalendarProvider provider) async {
    final greska = provider.imaCiklusUToku
        ? await provider.zabiljeziKraj(_odabraniDan)
        : await provider.zabiljeziPocetak(_odabraniDan);

    if (greska != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(greska)));
    }
  }

  Future<void> _potvrdiBrisanje(Ciklus ciklus) async {
    final potvrda = await showDialog<bool>(
      context: context,
      builder: (kontekst) => AlertDialog(
        title: const Text('Brisanje ciklusa'),
        content: const Text('Da li sigurno želiš obrisati ovaj ciklus?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(kontekst, false),
            child: const Text('Odustani'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(kontekst, true),
            child: const Text('Obriši'),
          ),
        ],
      ),
    );

    if (potvrda == true && mounted) {
      await context.read<KalendarProvider>().obrisiCiklus(ciklus.id!);
    }
  }

  /// Obojeni krug za dane menstruacije. Za ostale dane vraća null,
  /// pa kalendar koristi svoj uobičajeni izgled.
  Widget? _celijaMenstruacije(KalendarProvider provider, DateTime dan) {
    if (!provider.jeDanMenstruacije(dan)) return null;
    return Container(
      margin: const EdgeInsets.all(6),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: LunaBoje.menstruacija,
        shape: BoxShape.circle,
      ),
      child: Text(
        '${dan.day}',
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  String _opisCiklusa(Ciklus ciklus) {
    final pocetak = _formatDatuma.format(ciklus.pocetak);
    if (ciklus.kraj == null) return '$pocetak – u toku';
    final kraj = _formatDatuma.format(ciklus.kraj!);
    final trajanje = ciklus.kraj!.difference(ciklus.pocetak).inDays + 1;
    return '$pocetak – $kraj ($trajanje dana)';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KalendarProvider>();
    final tekstTema = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const LunaAppBar(naslov: 'Kalendar'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LunaKartica(
            padding: const EdgeInsets.all(8),
            child: TableCalendar(
              locale: 'bs',
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2100, 12, 31),
              focusedDay: _fokusiraniDan,
              startingDayOfWeek: StartingDayOfWeek.monday,
              availableCalendarFormats: const {CalendarFormat.month: 'Mjesec'},
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
              ),
              selectedDayPredicate: (dan) => isSameDay(dan, _odabraniDan),
              onDaySelected: (odabrani, fokusirani) {
                setState(() {
                  _odabraniDan = DatumPomocnik.samoDatum(odabrani);
                  _fokusiraniDan = fokusirani;
                });
              },
              onPageChanged: (fokusirani) => _fokusiraniDan = fokusirani,
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (kontekst, dan, fokusirani) =>
                    _celijaMenstruacije(provider, dan),
                todayBuilder: (kontekst, dan, fokusirani) =>
                    _celijaMenstruacije(provider, dan),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.circle, size: 14, color: LunaBoje.menstruacija),
              const SizedBox(width: 6),
              Text('Menstruacija', style: tekstTema.bodySmall),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Odabrani dan: ${_formatDatuma.format(_odabraniDan)}',
            style: tekstTema.bodyMedium,
          ),
          const SizedBox(height: 8),
          LunaDugme(
            tekst: provider.imaCiklusUToku
                ? 'Kraj menstruacije'
                : 'Početak menstruacije',
            ikona: provider.imaCiklusUToku ? Icons.stop_circle_outlined : Icons.water_drop,
            onPressed: () => _naPritisakDugmeta(provider),
          ),
          const SizedBox(height: 24),
          Text('Historija ciklusa', style: tekstTema.titleMedium),
          const SizedBox(height: 8),
          if (provider.ciklusi.isEmpty)
            Text('Još nema zabilježenih ciklusa.', style: tekstTema.bodyMedium)
          else
            for (final ciklus in provider.ciklusi)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: LunaKartica(
                  padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _opisCiklusa(ciklus),
                          style: tekstTema.bodyMedium,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Obriši',
                        onPressed: () => _potvrdiBrisanje(ciklus),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}