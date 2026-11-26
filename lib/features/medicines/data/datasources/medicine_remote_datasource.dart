import 'package:medinfo/core/constants/api_constants.dart';
import 'package:medinfo/core/error/exceptions.dart';
import 'package:medinfo/core/network/api_client.dart';
import 'package:medinfo/features/medicines/data/models/medicine_model.dart';

abstract class MedicineRemoteDataSource {
  Future<List<MedicineModel>> getMedicines({String query = ''});

  Future<MedicineModel> addMedicine({
    required String nom,
    required String dci,
    required String dosage,
    required String forme,
    required String posologie,
    required String effetsSecondaires,
    required String contreIndications,
    required String interactions,
  });
}

class MedicineRemoteDataSourceImpl implements MedicineRemoteDataSource {
  final ApiClient apiClient;

  const MedicineRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<MedicineModel>> getMedicines({String query = ''}) async {
    final encodedQuery = Uri.encodeQueryComponent(query);
    final endpoint = query.isNotEmpty
        ? '${ApiConstants.medicinesEndpoint}?q=$encodedQuery'
        : ApiConstants.medicinesEndpoint;

    final response = await apiClient.get(endpoint);

    if (response is List) {
      return response
          .whereType<JsonMap>()
          .map(MedicineModel.fromJson)
          .toList();
    }

    throw const ServerException(
      message: 'Format inattendu pour la liste des médicaments.',
    );
  }

  @override
  Future<MedicineModel> addMedicine({
    required String nom,
    required String dci,
    required String dosage,
    required String forme,
    required String posologie,
    required String effetsSecondaires,
    required String contreIndications,
    required String interactions,
  }) async {
    final response = await apiClient.post(
      ApiConstants.medicinesEndpoint,
      requiresAuth: true,
      body: {
        'nom': nom,
        'dci': dci,
        'dosage': dosage,
        'forme': forme,
        'posologie': posologie,
        'effets_secondaires': effetsSecondaires,
        'contre_indications': contreIndications,
        'interactions': interactions,
      },
    );

    if (response is JsonMap) {
      return MedicineModel.fromJson(response);
    }

    throw const ServerException(
      message: "Réponse invalide lors de l'ajout du médicament.",
    );
  }
}