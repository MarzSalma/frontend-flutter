// screens/appartements/edit_appartement_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/appartement.dart';
import '../../providers/appartement_provider.dart';

class EditAppartementScreen extends StatefulWidget {
  final Appartement appartement;

  const EditAppartementScreen({super.key, required this.appartement});

  @override
  State<EditAppartementScreen> createState() => _EditAppartementScreenState();
}

class _EditAppartementScreenState extends State<EditAppartementScreen> {
  late final _formKey = GlobalKey<FormState>();
  late final _numeroController = TextEditingController(text: widget.appartement.numero);
  late final _surfaceController = TextEditingController(
    text: widget.appartement.surface?.toString() ?? '',
  );
  late int _selectedEtage = widget.appartement.numeroEtage;
  late String _selectedEtat = widget.appartement.etat;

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
        id: widget.appartement.id,
        numero: _numeroController.text.trim(),
        surface: double.tryParse(_surfaceController.text.trim()),
        etat: _selectedEtat.toUpperCase(),
        numeroEtage: _selectedEtage,
        residenceId: widget.appartement.residenceId ?? 1,
        residents: widget.appartement.residents,
        capaciteMax: widget.appartement.capaciteMax,
      );

      final success = await provider.updateAppartement(widget.appartement.id!, appartement);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Appartement modifié avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Erreur lors de la modification'),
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
        title: const Text('Modifier Appartement'),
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
                      : const Text('Modifier'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

