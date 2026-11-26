import 'package:medinfo/core/constants/api_constants.dart';
import 'package:medinfo/core/error/exceptions.dart';
import 'package:medinfo/core/network/api_client.dart';
import 'package:medinfo/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String username,
    required String password,
  });

  Future<UserModel> register({
    required String username,
    required String password,
    required String role,
    String email = '',
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  const AuthRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    final response = await apiClient.post(
      ApiConstants.loginEndpoint,
      body: {
        'username': username,
        'password': password,
      },
    );

    if (response is JsonMap) {
      return UserModel.fromJson(response);
    }
    throw const ServerException(message: 'Réponse invalide lors de la connexion.');
  }

  @override
  Future<UserModel> register({
    required String username,
    required String password,
    required String role,
    String email = '',
  }) async {
    final response = await apiClient.post(
      ApiConstants.registerEndpoint,
      body: {
        'username': username,
        'password': password,
        'role': role,
        if (email.isNotEmpty) 'email': email,
      },
    );

    if (response is JsonMap) {
      return UserModel.fromJson(response);
    }
    throw const ServerException(message: "Réponse invalide lors de l'inscription.");
  }
}