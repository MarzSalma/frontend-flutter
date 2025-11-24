// models/resident.dart
class Resident {
  final int? id;
  final String nom;
  final String prenom;
  final String email;
  final String? telephone;
  final String? dateNaissance;
  final String? dateEntree;
  final int? appartementId;

  Resident({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.telephone,
    this.dateNaissance,
    this.dateEntree,
    this.appartementId,
  });

  factory Resident.fromJson(Map<String, dynamic> json) {
    return Resident(
      id: json['id'] as int?,
      nom: json['nom'] as String,
      prenom: json['prenom'] as String,
      email: json['email'] as String,
      telephone: json['telephone'] as String? ?? json['numero_telephone'] as String?,
      dateNaissance: json['dateNaissance'] as String? ?? json['date_naissance'] as String?,
      dateEntree: json['dateEntree'] as String? ?? json['date_entree'] as String?,
      appartementId: json['appartementId'] as int? ?? json['appartement_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'dateNaissance': dateNaissance,
      'dateEntree': dateEntree,
      'appartementId': appartementId,
    };
  }

  String get fullName => '$prenom $nom';
  bool get hasAppartement => appartementId != null;
  String? get appartementNumero => null; // à remplir si l'API renvoie l'appartement avec numéro
}