// models/etage.dart
class Etage {
  final int? id;
  final int numero;
  final int? residenceId;

  Etage({
    this.id,
    required this.numero,
    this.residenceId,
  });

  factory Etage.fromJson(Map<String, dynamic> json) {
    return Etage(
      id: json['id'] as int?,
      numero: json['numero_etage'] as int? ?? json['numero'] as int,
      residenceId: json['residence_id'] as int? ?? json['residence']?['id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'numero_etage': numero,
      'residence_id': residenceId,
    };
  }
}

