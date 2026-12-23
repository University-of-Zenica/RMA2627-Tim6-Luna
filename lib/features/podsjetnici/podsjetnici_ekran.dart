import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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

  String _oznakaTipa(String tip) {
    switch (tip) {
      case 'kontracepcija':
        return 'Kontracepcija';
      case 'pregled':
        return 'Ginekološki pregled';
      default:
        return 'Terapija';
    }
  }

  String _oznakaPonavljanja(String ponavljanje) {
    switch (ponavljanje) {
      case 'dnevno':
        return 'Dnevno';
      case 'sedmicno':
        return 'Sedmično';
      case 'mjesecno':
        return 'Mjesečno';
      default:
        return 'Nema';
    }
  }

  String _formatirajDatumVrijeme(DateTime dt) {
    final dan = dt.day.toString().padLeft(2, '0');
    final mjesec = dt.month.toString().padLeft(2, '0');
    final sat = dt.hour.toString().padLeft(2, '0');
    final minuta = dt.minute.toString().padLeft(2, '0');
    return '$dan.$mjesec.${dt.year}. u $sat:$minuta';
  }

  Future<void> _otvoriFormuZaDodavanje(BuildContext context) async {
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
                    'Novi podsjetnik',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: tip,
                    decoration: const InputDecoration(
                      labelText: 'Tip podsjetnika',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'terapija',
                        child: Text('Terapija'),
                      ),
                      DropdownMenuItem(
                        value: 'kontracepcija',
                        child: Text('Kontracepcija'),
                      ),
                      DropdownMenuItem(
                        value: 'pregled',
                        child: Text('Ginekološki pregled'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setModalState(() => tip = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: naslovController,
                    decoration: const InputDecoration(
                      labelText: 'Naslov',
                      hintText: 'npr. Vitamin D, Tableta, Redovni pregled',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: ponavljanje,
                    decoration: const InputDecoration(
                      labelText: 'Ponavljanje',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'nema', child: Text('Nema')),
                      DropdownMenuItem(value: 'dnevno', child: Text('Dnevno')),
                      DropdownMenuItem(
                        value: 'sedmicno',
                        child: Text('Sedmično'),
                      ),
                      DropdownMenuItem(
                        value: 'mjesecno',
                        child: Text('Mjesečno'),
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
                            final t = await showTimePicker(
                              context: ctx,
                              initialTime: odabranoVrijeme,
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
                    tekst: 'Spremi podsjetnik',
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

    return Scaffold(
      appBar: const LunaAppBar(naslov: 'Podsjetnici'),
      body: provider.ucitavanje
          ? const Center(child: CircularProgressIndicator())
          : provider.podsjetnici.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Nemaš još nijedan podsjetnik.\nDodaj terapiju, kontracepciju ili pregled.',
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
                                  '${_oznakaTipa(p.tip)} • ${_oznakaPonavljanja(p.ponavljanje)}',
                                  style: tekstTema.bodySmall?.copyWith(
                                    color: sema.primary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formatirajDatumVrijeme(p.datumVrijeme),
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
        label: const Text('Dodaj'),
      ),
    );
  }
}