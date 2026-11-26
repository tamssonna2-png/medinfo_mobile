import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/admin/domain/entities/pro_request_entity.dart';

typedef ProRequestsResult = ({List<ProRequestEntity>? items, Failure? failure});
typedef ProDecisionResult = ({ProRequestEntity? user, Failure? failure});

abstract class AdminProRepository {
  Future<ProRequestsResult> getProRequests({String statut = 'PENDING'});
  Future<ProDecisionResult> approveProRequest(int userId);
  Future<ProDecisionResult> rejectProRequest(int userId);
}
