import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/postavke_provider.dart';
import '../../core/prevodi.dart';
import '../../core/widgets/luna_app_bar.dart';
import '../../core/widgets/luna_dugme.dart';
import '../../core/widgets/luna_kartica.dart';
import 'podsjetnik_model.dart';
import 'podsjetnici_provider.dart';

class PodsjetniciEkran extends StatefulWidget {
  const PodsjetniciEkran({super.key});

  @override
  State<PodsjetniciEkran> createState() => _PodsjetniciEkranState();
}

class _PodsjetniciEkranState extends State<PodsjetniciEkran> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PodsjetniciProvider>().ucitaj();
    });
  }

  String _oznakaTipa(BuildContext context, String tip) {
    switch (tip) {
      case 'kontracepcija':
        return context.t('pod_tip_kontracepcija');
      case 'pregled':
        return context.t('pod_tip_pregled');
      default:
        return context.t('pod_tip_terapija');
    }
  }

  String _oznakaPonavljanja(BuildContext context, String ponavljanje) {
    switch (ponavljanje) {
      case 'dnevno':
        return context.t('pod_pon_dnevno');
      case 'sedmicno':
        return context.t('pod_pon_sedmicno');
      case 'mjesecno':
        return context.t('pod_pon_mjesecno');
      default:
        return context.t('pod_pon_nema');
    }
  }

  String _formatirajDatumVrijeme(DateTime dt, String veznikU) {
    final dan = dt.day.toString().padLeft(2, '0');
    final mjesec = dt.month.toString().padLeft(2, '0');
    final sat = dt.hour.toString().padLeft(2, '0');
    final minuta = dt.minute.toString().padLeft(2, '0');
    return '$dan.$mjesec.${dt.year}. $veznikU $sat:$minuta';
  }

  Future<void> _otvoriFormuZaDodavanje(BuildContext context) async {
    final jezik = context.read<PostavkeProvider>().jezik;
    String tr(String kljuc) => Prevodi.dohvati(jezik, kljuc);

    final naslovController = TextEditingController();
    String tip = 'terapija';
    String ponavljanje = 'dnevno';
    DateTime odabraniDatum = DateTime.now().add(const Duration(minutes: 15));
    TimeOfDay odabranoVrijeme = TimeOfDay.fromDateTime(odabraniDatum);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tr('pod_novi'),
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: tip,
                    decoration: InputDecoration(
                      labelText: tr('pod_tip_label'),
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'terapija',
                        child: Text(tr('pod_tip_terapija')),
                      ),
                      DropdownMenuItem(
                        value: 'kontracepcija',
                        child: Text(tr('pod_tip_kontracepcija')),
                      ),
                      DropdownMenuItem(
                        value: 'pregled',
                        child: Text(tr('pod_tip_pregled')),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setModalState(() => tip = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: naslovController,
                    decoration: InputDecoration(
                      labelText: tr('pod_naslov_label'),
                      hintText: tr('pod_naslov_hint'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: ponavljanje,
                    decoration: InputDecoration(
                      labelText: tr('pod_ponavljanje_label'),
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'nema',
                        child: Text(tr('pod_pon_nema')),
                      ),
                      DropdownMenuItem(
                        value: 'dnevno',
                        child: Text(tr('pod_pon_dnevno')),
                      ),
                      DropdownMenuItem(
                        value: 'sedmicno',
                        child: Text(tr('pod_pon_sedmicno')),
                      ),
                      DropdownMenuItem(
                        value: 'mjesecno',
                        child: Text(tr('pod_pon_mjesecno')),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setModalState(() => ponavljanje = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            '${odabraniDatum.day.toString().padLeft(2, '0')}.${odabraniDatum.month.toString().padLeft(2, '0')}.${odabraniDatum.year}.',
                          ),
                          onPressed: () async {
                            final d = await showDatePicker(
                              context: ctx,
                              initialDate: odabraniDatum,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365 * 2),
                              ),
                            );
                            if (d != null) {
                              setModalState(() => odabraniDatum = d);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.access_time_outlined),
                          label: Text(odabranoVrijeme.format(ctx)),
                          onPressed: () async {
                            final satiController = TextEditingController(
                              text: odabranoVrijeme.hour.toString().padLeft(2, '0'),
                            );
                            final minuteController = TextEditingController(
                              text: odabranoVrijeme.minute.toString().padLeft(2, '0'),
                            );

                            final t = await showDialog<TimeOfDay>(
                              context: ctx,
                              builder: (dialogCtx) => AlertDialog(
                                title: Text(tr('pod_odaberi_vrijeme')),
                                content: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: satiController,
                                        keyboardType: TextInputType.number,
                                        maxLength: 2,
                                        textAlign: TextAlign.center,
                                        decoration: InputDecoration(
                                          labelText: tr('ob_sati_label'),
                                          counterText: '',
                                          border: const OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 10),
                                      child: Text(
                                        ':',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: TextField(
                                        controller: minuteController,
                                        keyboardType: TextInputType.number,
                                        maxLength: 2,
                                        textAlign: TextAlign.center,
                                        decoration: InputDecoration(
                                          labelText: tr('ob_minute_label'),
                                          counterText: '',
                                          border: const OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dialogCtx),
                                    child: Text(tr('ob_otkazi')),
                                  ),
                                  FilledButton(
                                    onPressed: () {
                                      final h = int.tryParse(satiController.text) ?? -1;
                                      final m = int.tryParse(minuteController.text) ?? -1;
                                      if (h >= 0 && h <= 23 && m >= 0 && m <= 59) {
                                        Navigator.pop(
                                          dialogCtx,
                                          TimeOfDay(hour: h, minute: m),
                                        );
                                      }
                                    },
                                    child: Text(tr('ob_spremi')),
                                  ),
                                ],
                              ),
                            );

                            if (t != null) {
                              setModalState(() => odabranoVrijeme = t);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  LunaDugme(
                    tekst: tr('pod_spremi_podsjetnik'),
                    ikona: Icons.check,
                    onPressed: () async {
                      final naslov = naslovController.text.trim();
                      if (naslov.isEmpty) return;

                      final datumVrijeme = DateTime(
                        odabraniDatum.year,
                        odabraniDatum.month,
                        odabraniDatum.day,
                        odabranoVrijeme.hour,
                        odabranoVrijeme.minute,
                      );

                      final novi = Podsjetnik(
                        tip: tip,
                        naslov: naslov,
                        datumVrijeme: datumVrijeme,
                        ponavljanje: ponavljanje,
                        aktivan: true,
                      );

                      await context.read<PodsjetniciProvider>().dodaj(novi);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PodsjetniciProvider>();
    final sema = Theme.of(context).colorScheme;
    final tekstTema = Theme.of(context).textTheme;
    final veznikU = context.t('pod_u');

    return Scaffold(
      appBar: LunaAppBar(naslov: context.t('pod_naslov')),
      body: provider.ucitavanje
          ? const Center(child: CircularProgressIndicator())
          : provider.podsjetnici.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      context.t('pod_prazno'),
                      textAlign: TextAlign.center,
                      style: tekstTema.bodyMedium?.copyWith(
                        color: sema.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: provider.podsjetnici.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final p = provider.podsjetnici[index];
                    return LunaKartica(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.naslov,
                                  style: tekstTema.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_oznakaTipa(context, p.tip)} • ${_oznakaPonavljanja(context, p.ponavljanje)}',
                                  style: tekstTema.bodySmall?.copyWith(
                                    color: sema.primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatirajDatumVrijeme(p.datumVrijeme, veznikU),
                                  style: tekstTema.bodySmall?.copyWith(
                                    color: sema.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: p.aktivan,
                            onChanged: (v) => provider.promijeniStatus(p, v),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              color: sema.error,
                            ),
                            onPressed: () => provider.obrisi(p),
                          ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _otvoriFormuZaDodavanje(context),
        icon: const Icon(Icons.add),
        label: Text(context.t('pod_dodaj')),
      ),
    );
  }
}