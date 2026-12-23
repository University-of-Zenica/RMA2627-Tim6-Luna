import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'clanak.dart';
import 'clanci_provider.dart';

class ClanciEkran extends StatelessWidget {
  const ClanciEkran({super.key});

  static const List> _faze = [
    {'id': 'sve', 'naziv': 'Sve'},
    {'id': 'menstrualna', 'naziv': 'Menstrualna'},
    {'id': 'folikularna', 'naziv': 'Folikularna'},
    {'id': 'ovulacija', 'naziv': 'Ovulacija'},
    {'id': 'lutealna', 'naziv': 'Lutealna'},
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClanciProvider>();
    final clanci = provider.clanci;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edukativni članci'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: _faze.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final faza = _faze[index];
                final odabrano = provider.odabranaFaza == faza['id'];
                return ChoiceChip(
                  label: Text(faza['naziv']!),
                  selected: odabrano,
                  onSelected: (_) => provider.postaviFazu(faza['id']!),
                );
              },
            ),
          ),
          Expanded(
            child: clanci.isEmpty
                ? const Center(
                    child: Text('Nema članaka za odabranu fazu.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: clanci.length,
                    itemBuilder: (context, index) {
                      final clanak = clanci[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            clanak.naslov,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${clanak.kategorija} • ${clanak.vrijemeCitanja} min čitanja',
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _prikaziDetalje(context, clanak),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _prikaziDetalje(BuildContext context, Clanak clanak) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                clanak.kategorija.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                clanak.naslov,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '${clanak.vrijemeCitanja} min čitanja',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Text(
                clanak.sadrzaj,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                    ),
              ),
            ],
          g),
        );
      },
    );
  }
}