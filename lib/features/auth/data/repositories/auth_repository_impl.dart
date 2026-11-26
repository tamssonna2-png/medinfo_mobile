import 'package:medinfo/core/error/exceptions.dart';
import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/core/storage/token_storage.dart';
import 'package:medinfo/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:medinfo/features/auth/domain/entities/user_entity.dart';
import 'package:medinfo/features/auth/domain/repositories/auth_repository.dart';

typedef AuthResult = ({UserEntity? user, Failure? failure});

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;

  const AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.tokenStorage,
  });

  @override
  Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    try {
      final user = await remoteDataSource.login(
        username: username,
        password: password,
      );
      await tokenStorage.saveSession(
        token: user.token,
        username: user.username,
        role: user.role,
        estValide: user.estValide,
        statutPro: user.statutPro,
      );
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
        failure: const ServerFailure('Erreur inattendue lors de la connexion.'),
      );
    }
  }

  @override
  Future<AuthResult> register({
    required String username,
    required String password,
    required String role,
    String email = '',
  }) async {
    try {
      final user = await remoteDataSource.register(
        username: username,
        password: password,
        role: role,
        email: email,
      );
      await tokenStorage.saveSession(
        token: user.token,
        username: user.username,
        role: user.role,
        estValide: user.estValide,
        statutPro: user.statutPro,
      );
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
        failure: const ServerFailure("Erreur inattendue lors de l'inscription."),
      );
    }
  }
}