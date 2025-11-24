// models/residence.dart
class Residence {
  final int? id;
  final String nom;
  final String adresse;
  final int nombreEtages;

  Residence({
    this.id,
    required this.nom,
    required this.adresse,
    this.nombreEtages = 6,
  });

  factory Residence.fromJson(Map<String, dynamic> json) {
    return Residence(
      id: json['id'] as int?,
      nom: json['nom'] as String,
      adresse: json['adresse'] as String,
      nombreEtages: json['nombre_etages'] as int? ?? 6,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'adresse': adresse,
      'nombre_etages': nombreEtages,
    };
  }
}

