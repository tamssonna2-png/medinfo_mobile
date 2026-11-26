import 'package:medinfo/core/error/exceptions.dart';
import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/admin/data/datasources/admin_pro_remote_datasource.dart';
import 'package:medinfo/features/admin/domain/repositories/admin_pro_repository.dart';

class AdminProRepositoryImpl implements AdminProRepository {
  final AdminProRemoteDataSource remoteDataSource;

  const AdminProRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ProRequestsResult> getProRequests({String statut = 'PENDING'}) async {
    try {
      final items = await remoteDataSource.getProRequests(statut: statut);
      return (items: items, failure: null);
    } on UnauthorizedException catch (e) {
      return (items: null, failure: UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return (items: null, failure: NetworkFailure(e.message));
    } on ServerException catch (e) {
      return (items: null, failure: ServerFailure(e.message));
    } catch (_) {
      return (
        items: null,
        failure: const ServerFailure('Erreur inattendue lors du chargement des demandes PRO.'),
      );
    }
  }

  @override
  Future<ProDecisionResult> approveProRequest(int userId) async {
    try {
      final user = await remoteDataSource.approveProRequest(userId);
      return (user: user, failure: null);
    } on UnauthorizedException catch (e) {
      return (user: null, failure: UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return (user: null, failure: NetworkFailure(e.message));
    } on ServerException catch (e) {
      return (user: null, failure: ServerFailure(e.message));
    } catch (_) {
      return (
        user: null,
        failure: const ServerFailure('Erreur inattendue lors de la validation du compte PRO.'),
      );
    }
  }

  @override
  Future<ProDecisionResult> rejectProRequest(int userId) async {
    try {
      final user = await remoteDataSource.rejectProRequest(userId);
      return (user: user, failure: null);
    } on UnauthorizedException catch (e) {
      return (user: null, failure: UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return (user: null, failure: NetworkFailure(e.message));
    } on ServerException catch (e) {
      return (user: null, failure: ServerFailure(e.message));
    } catch (_) {
      return (
        user: null,
        failure: const ServerFailure('Erreur inattendue lors du refus du compte PRO.'),
      );
    }
  }
}
