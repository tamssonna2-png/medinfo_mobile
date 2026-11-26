import 'dart:convert';
import 'dart:typed_data';

import 'package:medinfo/core/constants/api_constants.dart';
import 'package:medinfo/core/error/exceptions.dart';
import 'package:medinfo/core/network/api_client.dart';
import 'package:medinfo/features/ai_assistant/data/models/ai_response_model.dart';

abstract class AiAssistantRemoteDataSource {
  Future<AiResponseModel> askAssistant({
    String question = '',
    String medicament = '',
    Uint8List? imageBytes,
    String? mimeType,
  });
}

class AiAssistantRemoteDataSourceImpl implements AiAssistantRemoteDataSource {
  final ApiClient apiClient;

  const AiAssistantRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<AiResponseModel> askAssistant({
    String question = '',
    String medicament = '',
    Uint8List? imageBytes,
    String? mimeType,
  }) async {
    final body = <String, dynamic>{
      if (question.isNotEmpty) 'question': question,
      if (medicament.isNotEmpty) 'medicament': medicament,
      if (imageBytes != null && imageBytes.isNotEmpty) ...{
        'image_base64': base64Encode(imageBytes),
        'mime_type': mimeType ?? 'image/jpeg',
      },
    };

    final response = await apiClient.post(
      ApiConstants.aiAskEndpoint,
      body: body,
    );

    if (response is JsonMap) {
      return AiResponseModel.fromJson(response);
    }

    throw const ServerException(
      message: "Réponse invalide de l'assistant IA.",
    );
  }
}