import 'package:medinfo/features/admin/domain/repositories/admin_pro_repository.dart';

class GetProRequestsUseCase {
  final AdminProRepository repository;

  const GetProRequestsUseCase(this.repository);

  Future<ProRequestsResult> call({String statut = 'PENDING'}) {
    return repository.getProRequests(statut: statut);
  }
}
