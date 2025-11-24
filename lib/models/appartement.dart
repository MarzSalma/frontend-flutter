// models/appartement.dart
import 'resident.dart';

class Appartement {
  final int? id;
  final String numero;
  final double? surface;
  final String etat; // "LIBRE" ou "OCCUPE"
  final int numeroEtage; // 1, 2, 3, 4, 5, 6
  final int? residenceId; // Lien avec la résidence
  final List<Resident>? residents;
  final int capaciteMax;

  Appartement({
    this.id,
    required this.numero,
    this.surface,
    required this.etat,
    required this.numeroEtage,
    this.residenceId,
    this.residents,
    this.capaciteMax = 5,
  });

  factory Appartement.fromJson(Map<String, dynamic> json) {
    // Gérer le nombre de résidents
    List<Resident>? residentsList;
    int nombreResidentsCompte = 0;

    if (json['residents'] is List) {
      residentsList = (json['residents'] as List<dynamic>)
          .map((e) => Resident.fromJson(e as Map<String, dynamic>))
          .toList();
      nombreResidentsCompte = residentsList.length;
    } else if (json['nombreResidents'] != null) {
      nombreResidentsCompte = json['nombreResidents'] as int;
    }

    return Appartement(
      id: json['id'] as int?,
      numero: json['numero'] as String,
      surface: (json['surface'] as num?)?.toDouble(),
      etat: json['etat'] as String? ?? 'LIBRE',
      numeroEtage: json['numeroEtage'] as int? ?? json['numero_etage'] as int? ?? 1,
      residenceId: json['residenceId'] as int?,
      residents: residentsList,
      capaciteMax: json['capaciteMax'] as int? ?? 5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'numero': numero,
      'surface': surface,
      'etat': etat.toUpperCase(),
      'numeroEtage': numeroEtage,
      'residenceId': residenceId ?? 1, // Default residenceId = 1
      'capaciteMax': capaciteMax,
    };
  }

  // Getters
  bool get isLibre => etat == 'LIBRE';
  bool get isOccupe => etat == 'OCCUPE';

  String get etatLabel => isLibre ? 'Libre' : 'Occupé';

  int get nombreResidents => residents?.length ?? 0;

  bool get peutAccueillirResident => nombreResidents < capaciteMax;
}

