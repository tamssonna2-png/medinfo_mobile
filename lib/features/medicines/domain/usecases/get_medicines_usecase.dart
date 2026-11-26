import 'package:medinfo/features/medicines/domain/repositories/medicine_repository.dart';

class GetMedicinesUseCase {
  final MedicineRepository _repository;

  const GetMedicinesUseCase(this._repository);

  Future<MedicinesListResult> call({String query = ''}) {
    return _repository.getMedicines(query: query.trim());
  }
}