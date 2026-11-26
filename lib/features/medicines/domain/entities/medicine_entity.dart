class MedicineEntity {
  final int id;
  final String nom;
  final String dci;
  final String dosage;
  final String forme;
  final String posologie;
  final String effetsSecondaires;
  final String contreIndications;
  final String interactions;
  final String? ajouteParUsername;
  final DateTime? dateCreation;

  const MedicineEntity({
    required this.id,
    required this.nom,
    required this.dci,
    required this.dosage,
    required this.forme,
    required this.posologie,
    required this.effetsSecondaires,
    required this.contreIndications,
    required this.interactions,
    this.ajouteParUsername,
    this.dateCreation,
  });
}