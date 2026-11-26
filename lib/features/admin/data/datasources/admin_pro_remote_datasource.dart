import 'package:medinfo/core/error/exceptions.dart';
import 'package:medinfo/core/network/api_client.dart';
import 'package:medinfo/features/admin/data/models/pro_request_model.dart';

abstract class AdminProRemoteDataSource {
  Future<List<ProRequestModel>> getProRequests({String statut = 'PENDING'});
  Future<ProRequestModel> approveProRequest(int userId);
  Future<ProRequestModel> rejectProRequest(int userId);
}

class AdminProRemoteDataSourceImpl implements AdminProRemoteDataSource {
  final ApiClient apiClient;

  const AdminProRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<ProRequestModel>> getProRequests({String statut = 'PENDING'}) async {
    final response = await apiClient.get(
      '/admin/pro-requests/?statut=$statut',
      requiresAuth: true,
    );
    if (response is JsonMap) {
      final rawList = response['results'] as List? ?? const [];
      return rawList
          .map((e) => ProRequestModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    throw const ServerException(message: 'Réponse invalide pour la liste des demandes PRO.');
  }

  @override
  Future<ProRequestModel> approveProRequest(int userId) async {
    final response = await apiClient.post(
      '/admin/pro-requests/$userId/approve/',
      body: const {},
      requiresAuth: true,
    );
    if (response is JsonMap && response['user'] is Map) {
      return ProRequestModel.fromJson(
        Map<String, dynamic>.from(response['user'] as Map),
      );
    }
    throw const ServerException(message: 'Réponse invalide lors de la validation PRO.');
  }

  @override
  Future<ProRequestModel> rejectProRequest(int userId) async {
    final response = await apiClient.post(
      '/admin/pro-requests/$userId/reject/',
      body: const {},
      requiresAuth: true,
    );
    if (response is JsonMap && response['user'] is Map) {
      return ProRequestModel.fromJson(
        Map<String, dynamic>.from(response['user'] as Map),
      );
    }
    throw const ServerException(message: 'Réponse invalide lors du refus PRO.');
  }
}