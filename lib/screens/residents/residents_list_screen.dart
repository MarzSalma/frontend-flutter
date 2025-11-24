// screens/residents/residents_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/resident_provider.dart';
import '../../models/resident.dart';
import 'add_resident_screen.dart';
import 'resident_detail_screen.dart';


class ResidentsListScreen extends StatelessWidget {
  const ResidentsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<ResidentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.residents.isEmpty) {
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
                    onPressed: () => provider.loadResidents(),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (provider.residents.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('Aucun résident',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Text('Ajoutez votre premier résident',
                      style: TextStyle(color: Colors.grey[500])),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadResidents(),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: provider.residents.length,
              itemBuilder: (context, index) {
                final resident = provider.residents[index];
                return _ResidentCard(resident: resident);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddResidentScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ResidentCard extends StatelessWidget {
  final Resident resident;

  const _ResidentCard({required this.resident});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor,
          child: Text(
            resident.prenom[0].toUpperCase(),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(resident.fullName,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(resident.email),
            if (resident.appartementNumero != null)
              Row(
                children: [
                  const Icon(Icons.apartment, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('Appt ${resident.appartementNumero}',
                      style: const TextStyle(color: Colors.grey)),
                ],
              ),
          ],
        ),
        trailing: Icon(
          resident.hasAppartement ? Icons.home : Icons.home_outlined,
          color: resident.hasAppartement ? Colors.green : Colors.grey,
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ResidentDetailScreen(resident: resident),
            ),
          );
        },
      ),
    );
  }
}