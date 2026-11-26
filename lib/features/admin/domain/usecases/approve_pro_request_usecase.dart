import 'package:medinfo/features/admin/domain/repositories/admin_pro_repository.dart';

class ApproveProRequestUseCase {
  final AdminProRepository repository;

  const ApproveProRequestUseCase(this.repository);

  Future<ProDecisionResult> call(int userId) {
    return repository.approveProRequest(userId);
  }
}
