import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/postavke_provider.dart';
import '../../core/prevodi.dart';
import '../../core/rute.dart';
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
    final jezik = context.read<PostavkeProvider>().jezik;
    final naslov = Prevodi.dohvati(jezik, 'kal_brisanje_naslov');
    final opis = Prevodi.dohvati(jezik, 'kal_brisanje_opis');
    final odustani = Prevodi.dohvati(jezik, 'kal_odustani');
    final obrisi = Prevodi.dohvati(jezik, 'kal_obrisi');

    final potvrda = await showDialog<bool>(
      context: context,
      builder: (kontekst) => AlertDialog(
        title: Text(naslov),
        content: Text(opis),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(kontekst, false),
            child: Text(odustani),
          ),
          TextButton(
            onPressed: () => Navigator.pop(kontekst, true),
            child: Text(obrisi),
          ),
        ],
      ),
    );

    if (potvrda == true && mounted) {
      await context.read<KalendarProvider>().obrisiCiklus(ciklus.id!);
    }
  }

  /// Obojeni krug za posebne dane, po prioritetu:
  /// menstruacija, predviđena menstruacija, ovulacija, plodni dani.
  /// Za ostale dane vraća null, pa kalendar koristi svoj uobičajeni izgled.
  Widget? _celijaDana(KalendarProvider provider, DateTime dan) {
    final Color boja;
    var bijeliTekst = false;

    if (provider.jeDanMenstruacije(dan)) {
      boja = LunaBoje.menstruacija;
      bijeliTekst = true;
    } else if (provider.jePredvidjenDan(dan)) {
      boja = LunaBoje.predvidjenaMenstruacija;
    } else if (provider.jeOvulacija(dan)) {
      boja = LunaBoje.ovulacija;
    } else if (provider.jePlodanDan(dan)) {
      boja = LunaBoje.plodniDani;
    } else {
      return null;
    }

    return Container(
      margin: const EdgeInsets.all(6),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: boja, shape: BoxShape.circle),
      child: Text(
        '${dan.day}',
        style: TextStyle(color: bijeliTekst ? Colors.white : LunaBoje.tekst),
      ),
    );
  }

  String _opisCiklusa(
    BuildContext context,
    Ciklus ciklus,
    DateFormat formatDatuma,
  ) {
    final pocetak = formatDatuma.format(ciklus.pocetak);
    if (ciklus.kraj == null) return '$pocetak – ${context.t('kal_u_toku')}';
    final kraj = formatDatuma.format(ciklus.kraj!);
    final trajanje =
        DatumPomocnik.razlikaUDanima(ciklus.pocetak, ciklus.kraj!) + 1;
    return '$pocetak – $kraj ($trajanje ${context.t('kal_dana')})';
  }

  Widget _stavkaLegende(Color boja, String tekst, TextTheme tekstTema) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 14, color: boja),
        const SizedBox(width: 6),
        Text(tekst, style: tekstTema.bodySmall),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KalendarProvider>();
    final jezik = context.watch<PostavkeProvider>().jezik;
    final formatDatuma = DateFormat('d. MMM yyyy', jezik.kod);
    final tekstTema = Theme.of(context).textTheme;
    final prozor = provider.sljedeciPlodniProzor;

    return Scaffold(
      appBar: LunaAppBar(naslov: context.t('kal_naslov')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LunaKartica(
            padding: const EdgeInsets.all(8),
            child: TableCalendar(
              locale: jezik.kod,
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2100, 12, 31),
              focusedDay: _fokusiraniDan,
              startingDayOfWeek: StartingDayOfWeek.monday,
              availableCalendarFormats: {
                CalendarFormat.month: context.t('kal_mjesec'),
              },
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
                    _celijaDana(provider, dan),
                todayBuilder: (kontekst, dan, fokusirani) =>
                    _celijaDana(provider, dan),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              _stavkaLegende(
                LunaBoje.menstruacija,
                context.t('kal_menstruacija'),
                tekstTema,
              ),
              _stavkaLegende(
                LunaBoje.predvidjenaMenstruacija,
                context.t('kal_predvidjena'),
                tekstTema,
              ),
              _stavkaLegende(
                LunaBoje.plodniDani,
                context.t('kal_plodni_dani'),
                tekstTema,
              ),
              _stavkaLegende(
                LunaBoje.ovulacija,
                context.t('kal_ovulacija'),
                tekstTema,
              ),
            ],
          ),
          const SizedBox(height: 12),
          LunaKartica(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.t('kal_trenutna_faza')}: '
                  '${provider.faza != null ? context.t('faza_${provider.faza!.name}') : context.t('kal_nema_podataka')}',
                  style: tekstTema.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  provider.sljedecaMenstruacija == null
                      ? context.t('kal_sljedeca_nema')
                      : '${context.t('kal_sljedeca_procjena')}: '
                          '${formatDatuma.format(provider.sljedecaMenstruacija!)}',
                  style: tekstTema.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  prozor == null
                      ? context.t('kal_plodni_nema')
                      : '${context.t('kal_plodni_procjena')}: '
                          '${formatDatuma.format(prozor.pocetak)}'
                          ' – '
                          '${formatDatuma.format(prozor.kraj)}',
                  style: tekstTema.bodyMedium,
                ),
                if (prozor != null)
                  Text(
                    '${context.t('kal_ovulacija_procjena')}: '
                    '${formatDatuma.format(prozor.ovulacija)}',
                    style: tekstTema.bodyMedium,
                  ),
                const SizedBox(height: 8),
                Text(
                  context.t('kal_napomena'),
                  style: tekstTema.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${context.t('kal_odabrani_dan')}: ${formatDatuma.format(_odabraniDan)}',
            style: tekstTema.bodyMedium,
          ),
          const SizedBox(height: 8),
          LunaDugme(
            tekst: provider.imaCiklusUToku
                ? context.t('kal_kraj_menstruacije')
                : context.t('kal_pocetak_menstruacije'),
            ikona: provider.imaCiklusUToku
                ? Icons.stop_circle_outlined
                : Icons.water_drop,
            onPressed: () => _naPritisakDugmeta(provider),
          ),
          const SizedBox(height: 8),
          LunaDugme(
            tekst: context.t('kal_unos_simptoma'),
            ikona: Icons.edit_note,
            ispunjeno: false,
            onPressed: () => Navigator.pushNamed(
              context,
              Rute.simptomi,
              arguments: _odabraniDan,
            ),
          ),
          const SizedBox(height: 8),
          LunaDugme(
            tekst: context.t('kal_historija_simptoma'),
            ikona: Icons.history,
            ispunjeno: false,
            onPressed: () =>
                Navigator.pushNamed(context, Rute.historijaSimptoma),
          ),
                    const SizedBox(height: 8),
          LunaDugme(
            tekst: 'Temperatura i testovi',
            ikona: Icons.thermostat,
            ispunjeno: false,
            onPressed: () => Navigator.pushNamed(
              context,
              Rute.temperatura,
              arguments: _odabraniDan,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            context.t('kal_historija_ciklusa'),
            style: tekstTema.titleMedium,
          ),
          const SizedBox(height: 8),
          if (provider.ciklusi.isEmpty)
            Text(
              context.t('kal_nema_ciklusa'),
              style: tekstTema.bodyMedium,
            )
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
                          _opisCiklusa(context, ciklus, formatDatuma),
                          style: tekstTema.bodyMedium,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: context.t('kal_obrisi'),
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