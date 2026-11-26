import 'dart:typed_data';

import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/ai_assistant/domain/entities/ai_response_entity.dart';

typedef AiAskResult = ({AiResponseEntity? response, Failure? failure});

abstract class AiAssistantRepository {
  Future<AiAskResult> askAssistant({
    String question = '',
    String medicament = '',
    Uint8List? imageBytes,
    String? mimeType,
  });
}