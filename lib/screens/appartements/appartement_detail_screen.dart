import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/appartement.dart';
import '../../providers/appartement_provider.dart';
import 'edit_appartement_screen.dart';

class AppartementDetailScreen extends StatefulWidget {
  final Appartement appartement;

  const AppartementDetailScreen({super.key, required this.appartement});

  @override
  State<AppartementDetailScreen> createState() => _AppartementDetailScreenState();
}

class _AppartementDetailScreenState extends State<AppartementDetailScreen> {
  late Appartement _appartement;

  @override
  void initState() {
    super.initState();
    _appartement = widget.appartement;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refreshAppartement();
  }

  Future<void> _refreshAppartement() async {
    final provider = Provider.of<AppartementProvider>(context, listen: false);
    await provider.loadAppartements();

    // Trouver l'appartement mis à jour
    final updated = provider.appartements.firstWhere(
      (a) => a.id == widget.appartement.id,
      orElse: () => widget.appartement,
    );

    if (mounted) {
      setState(() {
        _appartement = updated;
      });
    }
  }

  Future<void> _deleteAppartement(BuildContext context) async {
    if (!_appartement.isLibre) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de supprimer un appartement occupé'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer l\'appartement ${_appartement.numero} ?'),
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
      final provider = Provider.of<AppartementProvider>(context, listen: false);
      final success = await provider.deleteAppartement(_appartement.id!);

      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Appartement supprimé'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor = _appartement.isLibre ? Colors.green : Colors.orange;

    return Scaffold(
      appBar: AppBar(
        title: Text('Appartement ${_appartement.numero}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditAppartementScreen(appartement: _appartement),
                ),
              );
              // Rafraîchir après modification
              _refreshAppartement();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _deleteAppartement(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAppartement,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Statut
            Card(
              color: statusColor.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _appartement.isLibre ? Icons.check_circle : Icons.home,
                      color: statusColor,
                      size: 40,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _appartement.etatLabel,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Informations
          _InfoCard(
            icon: Icons.numbers,
            title: 'Numéro',
            value: _appartement.numero,
          ),
          _InfoCard(
            icon: Icons.layers,
            title: 'Étage',
            value: _appartement.numeroEtage.toString(),
          ),
          if (_appartement.surface != null)
            _InfoCard(
              icon: Icons.square_foot,
              title: 'Surface',
              value: '${_appartement.surface!.toStringAsFixed(0)} m²',
            ),
          _InfoCard(
            icon: Icons.people,
            title: 'Occupation',
            value: '${_appartement.nombreResidents}/${_appartement.capaciteMax} résidents',
          ),

          // Résidents
          if (_appartement.residents != null && _appartement.residents!.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Résidents',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._appartement.residents!.map((resident) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(resident.prenom[0].toUpperCase()),
                ),
                title: Text(resident.fullName),
                subtitle: Text(resident.email),
              ),
            )),
          ],
          ],
        ),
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
        title: Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}