import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/auth/domain/entities/user_entity.dart';
import 'package:medinfo/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;

  const LoginUseCase(this._repository);

  Future<({UserEntity? user, Failure? failure})> call({
    required String username,
    required String password,
  }) {
    return _repository.login(
      username: username.trim(),
      password: password,
    );
  }
}