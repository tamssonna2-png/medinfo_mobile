import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/auth/domain/entities/user_entity.dart';
import 'package:medinfo/features/auth/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _repository;

  const RegisterUseCase(this._repository);

  Future<({UserEntity? user, Failure? failure})> call({
    required String username,
    required String password,
    required String role,
    String email = '',
  }) {
    return _repository.register(
      username: username.trim(),
      password: password,
      role: role,
      email: email.trim(),
    );
  }
}