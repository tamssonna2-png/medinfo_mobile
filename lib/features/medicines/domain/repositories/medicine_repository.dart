import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/medicines/domain/entities/medicine_entity.dart';

typedef MedicinesListResult = ({List<MedicineEntity>? medicines, Failure? failure});
typedef MedicineActionResult = ({MedicineEntity? medicine, Failure? failure});

abstract class MedicineRepository {
  Future<MedicinesListResult> getMedicines({String query = ''});

  Future<MedicineActionResult> addMedicine({
    required String nom,
    required String dci,
    required String dosage,
    required String forme,
    required String posologie,
    required String effetsSecondaires,
    required String contreIndications,
    required String interactions,
  });
}