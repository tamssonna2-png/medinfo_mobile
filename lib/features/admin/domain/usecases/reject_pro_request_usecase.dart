import 'package:medinfo/features/admin/domain/repositories/admin_pro_repository.dart';

class RejectProRequestUseCase {
  final AdminProRepository repository;

  const RejectProRequestUseCase(this.repository);

  Future<ProDecisionResult> call(int userId) {
    return repository.rejectProRequest(userId);
  }
}
