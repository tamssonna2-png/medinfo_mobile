import 'dart:typed_data';

import 'package:medinfo/features/ai_assistant/domain/repositories/ai_assistant_repository.dart';

class AskAiAssistantUseCase {
  final AiAssistantRepository _repository;

  const AskAiAssistantUseCase(this._repository);

  Future<AiAskResult> call({
    String question = '',
    String medicament = '',
    Uint8List? imageBytes,
    String? mimeType,
  }) {
    return _repository.askAssistant(
      question: question.trim(),
      medicament: medicament.trim(),
      imageBytes: imageBytes,
      mimeType: mimeType,
    );
  }
}