// screens/residents/resident_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/resident.dart';
import '../../providers/resident_provider.dart';
import 'edit_resident_screen.dart';

class ResidentDetailScreen extends StatelessWidget {
  final Resident resident;

  const ResidentDetailScreen({super.key, required this.resident});

  Future<void> _deleteResident(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer ${resident.fullName} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final provider = Provider.of<ResidentProvider>(context, listen: false);
      final success = await provider.deleteResident(resident.id!);

      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Résident supprimé'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(resident.fullName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditResidentScreen(resident: resident),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteResident(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Theme.of(context).primaryColor,
              child: Text(
                resident.prenom[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 40,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _InfoCard(
            icon: Icons.person,
            title: 'Nom complet',
            value: resident.fullName,
          ),
          _InfoCard(
            icon: Icons.email,
            title: 'Email',
            value: resident.email,
          ),
          if (resident.telephone != null)
            _InfoCard(
              icon: Icons.phone,
              title: 'Téléphone',
              value: resident.telephone!,
            ),
          if (resident.dateNaissance != null)
            _InfoCard(
              icon: Icons.cake,
              title: 'Date de naissance',
              value: DateFormat('dd/MM/yyyy')
                  .format(DateTime.parse(resident.dateNaissance!)),
            ),
          if (resident.appartementNumero != null)
            _InfoCard(
              icon: Icons.apartment,
              title: 'Appartement',
              value: resident.appartementNumero!,
            ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}

