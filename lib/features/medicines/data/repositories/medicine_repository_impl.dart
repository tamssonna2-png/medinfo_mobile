import 'package:medinfo/core/error/exceptions.dart';
import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/medicines/data/datasources/medicine_remote_datasource.dart';
import 'package:medinfo/features/medicines/domain/repositories/medicine_repository.dart';

class MedicineRepositoryImpl implements MedicineRepository {
  final MedicineRemoteDataSource remoteDataSource;

  const MedicineRepositoryImpl({required this.remoteDataSource});

  @override
  Future<MedicinesListResult> getMedicines({String query = ''}) async {
    try {
      final medicines = await remoteDataSource.getMedicines(query: query);
      return (medicines: medicines, failure: null);
    } on UnauthorizedException catch (e) {
      return (medicines: null, failure: UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return (medicines: null, failure: NetworkFailure(e.message));
    } on ServerException catch (e) {
      return (medicines: null, failure: ServerFailure(e.message));
    } catch (_) {
      return (
        medicines: null,
        failure: const ServerFailure(
          'Erreur inattendue lors du chargement des médicaments.',
        ),
      );
    }
  }

  @override
  Future<MedicineActionResult> addMedicine({
    required String nom,
    required String dci,
    required String dosage,
    required String forme,
    required String posologie,
    required String effetsSecondaires,
    required String contreIndications,
    required String interactions,
  }) async {
    try {
      final medicine = await remoteDataSource.addMedicine(
        nom: nom,
        dci: dci,
        dosage: dosage,
        forme: forme,
        posologie: posologie,
        effetsSecondaires: effetsSecondaires,
        contreIndications: contreIndications,
        interactions: interactions,
      );
      return (medicine: medicine, failure: null);
    } on UnauthorizedException catch (e) {
      return (medicine: null, failure: UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return (medicine: null, failure: NetworkFailure(e.message));
    } on ServerException catch (e) {
      return (medicine: null, failure: ServerFailure(e.message));
    } catch (_) {
      return (
        medicine: null,
        failure: const ServerFailure(
          "Erreur inattendue lors de l'ajout du médicament.",
        ),
      );
    }
  }
}