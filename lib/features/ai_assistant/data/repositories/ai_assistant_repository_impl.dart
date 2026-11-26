import 'dart:typed_data';

import 'package:medinfo/core/error/exceptions.dart';
import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/ai_assistant/data/datasources/ai_assistant_remote_datasource.dart';
import 'package:medinfo/features/ai_assistant/domain/repositories/ai_assistant_repository.dart';

class AiAssistantRepositoryImpl implements AiAssistantRepository {
  final AiAssistantRemoteDataSource remoteDataSource;

  const AiAssistantRepositoryImpl({required this.remoteDataSource});

  @override
  Future<AiAskResult> askAssistant({
    String question = '',
    String medicament = '',
    Uint8List? imageBytes,
    String? mimeType,
  }) async {
    try {
      final response = await remoteDataSource.askAssistant(
        question: question,
        medicament: medicament,
        imageBytes: imageBytes,
        mimeType: mimeType,
      );
      return (response: response, failure: null);
    } on UnauthorizedException catch (e) {
      return (response: null, failure: UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return (response: null, failure: NetworkFailure(e.message));
    } on ServerException catch (e) {
      return (response: null, failure: ServerFailure(e.message));
    } catch (_) {
      return (
        response: null,
        failure: const ServerFailure(
          "Erreur inattendue lors de la communication avec l'assistant IA.",
        ),
      );
    }
  }
}