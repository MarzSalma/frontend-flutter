// screens/appartements/add_appartement_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/appartement_provider.dart';
import '../../models/appartement.dart';


class AddAppartementScreen extends StatefulWidget {
  const AddAppartementScreen({super.key});

  @override
  State<AddAppartementScreen> createState() => _AddAppartementScreenState();
}

class _AddAppartementScreenState extends State<AddAppartementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numeroController = TextEditingController();
  final _surfaceController = TextEditingController();
  int _selectedEtage = 1;
  String _selectedEtat = 'LIBRE';

  @override
  void dispose() {
    _numeroController.dispose();
    _surfaceController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AppartementProvider>(context, listen: false);

      final appartement = Appartement(
        numero: _numeroController.text.trim(),
        surface: double.tryParse(_surfaceController.text.trim()),
        etat: _selectedEtat.toUpperCase(),
        numeroEtage: _selectedEtage,
        residenceId: 1, // Par défaut, résidence 1
        residents: const [],
        capaciteMax: 5,
      );

      final success = await provider.addAppartement(appartement);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Appartement ajouté avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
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
        title: const Text('Nouvel Appartement'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _numeroController,
              decoration: const InputDecoration(
                labelText: 'Numéro d\'appartement *',
                prefixIcon: Icon(Icons.numbers),
                hintText: 'Ex: 1A, 2B, 301',
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Le numéro est requis' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _surfaceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Surface (m²)',
                prefixIcon: Icon(Icons.square_foot),
                hintText: 'Ex: 45.5',
              ),
              validator: (value) {
                if (value?.isNotEmpty ?? false) {
                  if (double.tryParse(value!) == null) {
                    return 'Valeur invalide';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<int>(
              initialValue: _selectedEtage,
              decoration: const InputDecoration(
                labelText: 'Étage *',
                prefixIcon: Icon(Icons.layers),
              ),
              items: List.generate(6, (index) => index + 1)
                  .map((etage) => DropdownMenuItem(
                value: etage,
                child: Text('Étage $etage'),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() => _selectedEtage = value!);
              },
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _selectedEtat,
              decoration: const InputDecoration(
                labelText: 'État *',
                prefixIcon: Icon(Icons.info),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'LIBRE',
                  child: Text('Libre'),
                ),
                DropdownMenuItem(
                  value: 'OCCUPE',
                  child: Text('Occupé'),
                ),
              ],
              onChanged: (value) {
                setState(() => _selectedEtat = value!);
              },
            ),
            const SizedBox(height: 8),

            const Card(
              color: Colors.blue,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.white),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Capacité maximale : 5 résidents',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Consumer<AppartementProvider>(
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
                      : const Text('Créer l\'appartement'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}