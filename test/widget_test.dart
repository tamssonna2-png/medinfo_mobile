import 'package:flutter_test/flutter_test.dart';
import 'package:medinfo/core/network/api_client.dart';
import 'package:medinfo/core/storage/token_storage.dart';
import 'package:medinfo/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:medinfo/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:medinfo/features/auth/domain/usecases/login_usecase.dart';
import 'package:medinfo/features/auth/domain/usecases/register_usecase.dart';
import 'package:medinfo/features/medicines/data/datasources/medicine_remote_datasource.dart';
import 'package:medinfo/features/medicines/data/repositories/medicine_repository_impl.dart';
import 'package:medinfo/features/medicines/domain/usecases/add_medicine_usecase.dart';
import 'package:medinfo/features/medicines/domain/usecases/get_medicines_usecase.dart';
import 'package:medinfo/main.dart';

void main() {
  testWidgets('MedInfoApp builds smoke test', (WidgetTester tester) async {
    final tokenStorage = TokenStorage();
    final apiClient = ApiClient(tokenStorage: tokenStorage);

    final authRemoteDataSource = AuthRemoteDataSourceImpl(apiClient: apiClient);
    final authRepository = AuthRepositoryImpl(
      remoteDataSource: authRemoteDataSource,
      tokenStorage: tokenStorage,
    );

    final medicineRemoteDataSource = MedicineRemoteDataSourceImpl(
      apiClient: apiClient,
    );
    final medicineRepository = MedicineRepositoryImpl(
      remoteDataSource: medicineRemoteDataSource,
    );

    await tester.pumpWidget(
      MedInfoApp(
        tokenStorage: tokenStorage,
        loginUseCase: LoginUseCase(authRepository),
        registerUseCase: RegisterUseCase(authRepository),
        getMedicinesUseCase: GetMedicinesUseCase(medicineRepository),
        addMedicineUseCase: AddMedicineUseCase(medicineRepository),
      ),
    );

    expect(find.text('Catalogue Médicaments'), findsOneWidget);
  });
}