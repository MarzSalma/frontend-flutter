// screens/appartements/appartements_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/appartement_provider.dart';
import '../../models/appartement.dart';
import 'add_appartement_screen.dart';
import 'appartement_detail_screen.dart';

class AppartementsListScreen extends StatefulWidget {
  const AppartementsListScreen({super.key});

  @override
  State<AppartementsListScreen> createState() => _AppartementsListScreenState();
}

class _AppartementsListScreenState extends State<AppartementsListScreen> {
  String _filter = 'Tous';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Filtres
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Tous', label: Text('Tous')),
                ButtonSegment(value: 'Libres', label: Text('Libres'), icon: Icon(Icons.check_circle, size: 16)),
                ButtonSegment(value: 'Occupés', label: Text('Occupés'), icon: Icon(Icons.home, size: 16)),
              ],
              selected: {_filter},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() => _filter = newSelection.first);
              },
            ),
          ),

          // Liste des appartements
          Expanded(
            child: Consumer<AppartementProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.appartements.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 60, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(provider.errorMessage!),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => provider.loadAppartements(),
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  );
                }

                List<Appartement> filteredAppartements = provider.appartements;
                if (_filter == 'Libres') {
                  filteredAppartements = provider.availableAppartements;
                } else if (_filter == 'Occupés') {
                  filteredAppartements = provider.occupiedAppartements;
                }

                if (filteredAppartements.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.apartment, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text('Aucun appartement',
                            style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.loadAppartements(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: filteredAppartements.length,
                    itemBuilder: (context, index) {
                      final appartement = filteredAppartements[index];
                      return _AppartementCard(appartement: appartement);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddAppartementScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AppartementCard extends StatelessWidget {
  final Appartement appartement;

  const _AppartementCard({required this.appartement});

  @override
  Widget build(BuildContext context) {
    final Color statusColor = appartement.isLibre ? Colors.green : Colors.orange;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            appartement.isLibre ? Icons.check_circle : Icons.home,
            color: statusColor,
          ),
        ),
        title: Text('Appartement ${appartement.numero}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Étage ${appartement.numeroEtage}'),
            if (appartement.surface != null)
              Text('${appartement.surface!.toStringAsFixed(0)} m²'),
            Row(
              children: [
                Icon(Icons.people, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${appartement.nombreResidents}/${appartement.capaciteMax}',
                    style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ],
        ),
        trailing: Chip(
          label: Text(
            appartement.etatLabel,
            style: const TextStyle(fontSize: 12, color: Colors.white),
          ),
          backgroundColor: statusColor,
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AppartementDetailScreen(appartement: appartement),
            ),
          );
        },
      ),
    );
  }
}