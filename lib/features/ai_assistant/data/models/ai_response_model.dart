import 'package:medinfo/features/ai_assistant/domain/entities/ai_response_entity.dart';

typedef JsonMap = Map<String, dynamic>;

class AiResponseModel extends AiResponseEntity {
  const AiResponseModel({
    required super.reponse,
    super.medicamentTrouve,
    required super.source,
    required super.avertissement,
  });

  factory AiResponseModel.fromJson(JsonMap json) {
    return AiResponseModel(
      reponse: json['reponse']?.toString() ?? '',
      medicamentTrouve: json['medicament_trouve']?.toString(),
      source: json['source']?.toString() ?? 'Assistant IA MEDINFO',
      avertissement: json['avertissement']?.toString() ?? '',
    );
  }
}