import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<({UserEntity? user, Failure? failure})> login({
    required String username,
    required String password,
  });

  Future<({UserEntity? user, Failure? failure})> register({
    required String username,
    required String password,
    required String role,
    String email = '',
  });
}