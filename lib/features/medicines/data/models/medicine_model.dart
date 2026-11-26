import 'package:medinfo/features/medicines/domain/entities/medicine_entity.dart';

typedef JsonMap = Map<String, dynamic>;

class MedicineModel extends MedicineEntity {
  const MedicineModel({
    required super.id,
    required super.nom,
    required super.dci,
    required super.dosage,
    required super.forme,
    required super.posologie,
    required super.effetsSecondaires,
    required super.contreIndications,
    required super.interactions,
    super.ajouteParUsername,
    super.dateCreation,
  });

  factory MedicineModel.fromJson(JsonMap json) {
    final rawDate = json['date_creation']?.toString();
    return MedicineModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nom: json['nom']?.toString() ?? '',
      dci: json['dci']?.toString() ?? '',
      dosage: json['dosage']?.toString() ?? '',
      forme: json['forme']?.toString() ?? '',
      posologie: json['posologie']?.toString() ?? '',
      effetsSecondaires: json['effets_secondaires']?.toString() ?? '',
      contreIndications: json['contre_indications']?.toString() ?? '',
      interactions: json['interactions']?.toString() ?? '',
      ajouteParUsername: json['ajoute_par_username']?.toString(),
      dateCreation: rawDate != null ? DateTime.tryParse(rawDate) : null,
    );
  }

  JsonMap toJson() {
    return {
      'nom': nom,
      'dci': dci,
      'dosage': dosage,
      'forme': forme,
      'posologie': posologie,
      'effets_secondaires': effetsSecondaires,
      'contre_indications': contreIndications,
      'interactions': interactions,
    };
  }
}