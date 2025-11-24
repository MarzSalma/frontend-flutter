// screens/residents/add_resident_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/resident.dart';
import '../../providers/resident_provider.dart';
import '../../providers/appartement_provider.dart';

class AddResidentScreen extends StatefulWidget {
  const AddResidentScreen({super.key});

  @override
  State<AddResidentScreen> createState() => _AddResidentScreenState();
}

class _AddResidentScreenState extends State<AddResidentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  DateTime? _dateNaissance;
  int? _selectedAppartementId;

  @override
  void initState() {
    super.initState();
    // Charger les appartements libres
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appProvider = Provider.of<AppartementProvider>(context, listen: false);
      appProvider.loadAppartements();
    });
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _dateNaissance = date);
    }
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedAppartementId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Veuillez sélectionner un appartement'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final provider = Provider.of<ResidentProvider>(context, listen: false);

      final resident = Resident(
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        email: _emailController.text.trim(),
        telephone: _telephoneController.text.trim().isEmpty
            ? null
            : _telephoneController.text.trim(),
        dateNaissance: _dateNaissance?.toIso8601String(),
        appartementId: _selectedAppartementId,
      );

      final success = await provider.addResident(resident);

      if (success && mounted) {
        // Recharger les appartements pour mettre à jour le compteur
        final appProvider = Provider.of<AppartementProvider>(context, listen: false);
        await appProvider.loadAppartements();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Résident ajouté avec succès'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop();
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Erreur lors de l\'ajout'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau Résident'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _prenomController,
              decoration: const InputDecoration(
                labelText: 'Prénom *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Le prénom est requis' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: 'Nom *',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Le nom est requis' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email *',
                prefixIcon: Icon(Icons.email),
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) return 'L\'email est requis';
                if (!value!.contains('@')) return 'Email invalide';
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _telephoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Téléphone',
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 16),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: Text(_dateNaissance == null
                  ? 'Date de naissance'
                  : DateFormat('dd/MM/yyyy').format(_dateNaissance!)),
              trailing: const Icon(Icons.arrow_drop_down),
              onTap: _selectDate,
            ),
            const SizedBox(height: 16),

            // Sélection d'appartement
            Consumer<AppartementProvider>(
              builder: (context, appProvider, child) {
                final availableAppartements = appProvider.availableAppartements;

                if (availableAppartements.isEmpty) {
                  return Card(
                    color: Colors.red[50],
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(Icons.warning, color: Colors.red[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Aucun appartement libre disponible',
                              style: TextStyle(color: Colors.red[700]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return DropdownButtonFormField<int>(
                  initialValue: _selectedAppartementId,
                  decoration: const InputDecoration(
                    labelText: 'Appartement *',
                    prefixIcon: Icon(Icons.apartment),
                  ),
                  items: availableAppartements.map((app) {
                    return DropdownMenuItem<int>(
                      value: app.id,
                      child: Text('Appt ${app.numero} (Étage ${app.numeroEtage})'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedAppartementId = value);
                  },
                  validator: (value) =>
                      value == null ? 'Sélectionnez un appartement' : null,
                );
              },
            ),
            const SizedBox(height: 24),

            Consumer<ResidentProvider>(
              builder: (context, provider, child) {
                return ElevatedButton(
                  onPressed: provider.isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: provider.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Ajouter le résident'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

