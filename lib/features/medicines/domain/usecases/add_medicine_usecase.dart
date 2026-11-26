import 'package:medinfo/features/medicines/domain/repositories/medicine_repository.dart';

class AddMedicineUseCase {
  final MedicineRepository _repository;

  const AddMedicineUseCase(this._repository);

  Future<MedicineActionResult> call({
    required String nom,
    String dci = '',
    String dosage = '',
    String forme = '',
    required String posologie,
    String effetsSecondaires = '',
    String contreIndications = '',
    String interactions = '',
  }) {
    return _repository.addMedicine(
      nom: nom.trim(),
      dci: dci.trim(),
      dosage: dosage.trim(),
      forme: forme.trim(),
      posologie: posologie.trim(),
      effetsSecondaires: effetsSecondaires.trim(),
      contreIndications: contreIndications.trim(),
      interactions: interactions.trim(),
    );
  }
}