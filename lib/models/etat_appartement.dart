// models/etat_appartement.dart
enum EtatAppartement {
  LIBRE('Libre'),
  OCCUPE('Occupé');

  final String label;

  const EtatAppartement(this.label);

  @override
  String toString() => name;
}

