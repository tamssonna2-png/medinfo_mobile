import 'package:flutter/material.dart';
import 'package:medinfo/core/network/api_client.dart';
import 'package:medinfo/core/storage/token_storage.dart';
import 'package:medinfo/features/admin/data/datasources/admin_pro_remote_datasource.dart';
import 'package:medinfo/features/admin/data/repositories/admin_pro_repository_impl.dart';
import 'package:medinfo/features/admin/domain/usecases/approve_pro_request_usecase.dart';
import 'package:medinfo/features/admin/domain/usecases/get_pro_requests_usecase.dart';
import 'package:medinfo/features/admin/domain/usecases/reject_pro_request_usecase.dart';
import 'package:medinfo/features/admin/presentation/providers/admin_pro_provider.dart';
import 'package:medinfo/features/admin/presentation/screens/admin_pro_requests_screen.dart';
import 'package:medinfo/features/ai_assistant/data/datasources/ai_assistant_remote_datasource.dart';
import 'package:medinfo/features/ai_assistant/data/repositories/ai_assistant_repository_impl.dart';
import 'package:medinfo/features/ai_assistant/domain/usecases/ask_ai_assistant_usecase.dart';
import 'package:medinfo/features/ai_assistant/presentation/screens/ai_assistant_screen.dart';
import 'package:medinfo/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:medinfo/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:medinfo/features/auth/domain/usecases/login_usecase.dart';
import 'package:medinfo/features/auth/domain/usecases/register_usecase.dart';
import 'package:medinfo/features/auth/presentation/screens/login_screen.dart';
import 'package:medinfo/features/medicines/data/datasources/medicine_remote_datasource.dart';
import 'package:medinfo/features/medicines/data/repositories/medicine_repository_impl.dart';
import 'package:medinfo/features/medicines/domain/usecases/add_medicine_usecase.dart';
import 'package:medinfo/features/medicines/domain/usecases/get_medicines_usecase.dart';
import 'package:medinfo/features/medicines/presentation/screens/medicine_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage: tokenStorage);

  final authRemoteDataSource = AuthRemoteDataSourceImpl(apiClient: apiClient);
  final authRepository = AuthRepositoryImpl(
    remoteDataSource: authRemoteDataSource,
    tokenStorage: tokenStorage,
  );
  final loginUseCase = LoginUseCase(authRepository);
  final registerUseCase = RegisterUseCase(authRepository);

  final medicineRemoteDataSource = MedicineRemoteDataSourceImpl(
    apiClient: apiClient,
  );
  final medicineRepository = MedicineRepositoryImpl(
    remoteDataSource: medicineRemoteDataSource,
  );
  final getMedicinesUseCase = GetMedicinesUseCase(medicineRepository);
  final addMedicineUseCase = AddMedicineUseCase(medicineRepository);

  final aiRemoteDataSource = AiAssistantRemoteDataSourceImpl(
    apiClient: apiClient,
  );
  final aiRepository = AiAssistantRepositoryImpl(
    remoteDataSource: aiRemoteDataSource,
  );
  final askAiAssistantUseCase = AskAiAssistantUseCase(aiRepository);

  final adminProRemoteDataSource = AdminProRemoteDataSourceImpl(
    apiClient: apiClient,
  );
  final adminProRepository = AdminProRepositoryImpl(
    remoteDataSource: adminProRemoteDataSource,
  );
  final adminProProvider = AdminProProvider(
    getProRequestsUseCase: GetProRequestsUseCase(adminProRepository),
    approveProRequestUseCase: ApproveProRequestUseCase(adminProRepository),
    rejectProRequestUseCase: RejectProRequestUseCase(adminProRepository),
  );

  runApp(
    MedInfoApp(
      tokenStorage: tokenStorage,
      loginUseCase: loginUseCase,
      registerUseCase: registerUseCase,
      getMedicinesUseCase: getMedicinesUseCase,
      addMedicineUseCase: addMedicineUseCase,
      askAiAssistantUseCase: askAiAssistantUseCase,
      adminProProvider: adminProProvider,
    ),
  );
}

class MedInfoApp extends StatefulWidget {
  final TokenStorage tokenStorage;
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final GetMedicinesUseCase getMedicinesUseCase;
  final AddMedicineUseCase addMedicineUseCase;
  final AskAiAssistantUseCase askAiAssistantUseCase;
  final AdminProProvider adminProProvider;

  const MedInfoApp({
    super.key,
    required this.tokenStorage,
    required this.loginUseCase,
    required this.registerUseCase,
    required this.getMedicinesUseCase,
    required this.addMedicineUseCase,
    required this.askAiAssistantUseCase,
    required this.adminProProvider,
  });

  @override
  State<MedInfoApp> createState() => _MedInfoAppState();
}

class _MedInfoAppState extends State<MedInfoApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  bool _isPro = false;
  bool _canAddMedicine = false;
  bool _isAdmin = false;
  String? _username;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  bool _checkIsAdmin(String? username, String? role) {
    if (username == null || username.isEmpty) return false;
    return role == 'ADMIN' || username.toLowerCase() == 'tamekem';
  }

  Future<void> _loadSession() async {
    final token = await widget.tokenStorage.getToken();
    final role = await widget.tokenStorage.getRole();
    final username = await widget.tokenStorage.getUsername();
    final estValide = await widget.tokenStorage.getEstValide();

    if (!mounted) return;

    final loggedIn = token != null && token.isNotEmpty;
    final proRole = loggedIn && role == 'PRO';

    setState(() {
      _isPro = proRole;
      _canAddMedicine = proRole && estValide;
      _username = loggedIn ? username : null;
      _isAdmin = loggedIn && _checkIsAdmin(username, role);
    });
  }

  void _showSnackBar(String message) {
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _logout() async {
    await widget.tokenStorage.clearSession();
    if (!mounted) return;
    setState(() {
      _isPro = false;
      _canAddMedicine = false;
      _isAdmin = false;
      _username = null;
    });
    _showSnackBar('Session déconnectée.');
  }

  void _openLogin() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          loginUseCase: widget.loginUseCase,
          //registerUseCase: widget.registerUseCase,
          onLoginSuccess: (user) {
            setState(() {
              _isPro = user.isPro;
              _canAddMedicine = user.canAddMedicine;
              _username = user.username;
              _isAdmin = _checkIsAdmin(user.username, user.role);
            });
            _navigatorKey.currentState?.pop();
            _showSnackBar('Connecté en tant que ${user.username}');
          },
          onRegisterSuccess: () async {
            await _loadSession();
          },
        ),
      ),
    );
  }

  void _openAdminScreen() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => AdminProRequestsScreen(provider: widget.adminProProvider),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      MedicineListScreen(
        key: ValueKey('meds-$_canAddMedicine-$_username'),
        getMedicinesUseCase: widget.getMedicinesUseCase,
        addMedicineUseCase: widget.addMedicineUseCase,
        canAddMedicine: _canAddMedicine,
        showPendingProBanner: _isPro && !_canAddMedicine,
      ),
      AiAssistantScreen(
        askAiAssistantUseCase: widget.askAiAssistantUseCase,
      ),
    ];

    return MaterialApp(
      title: 'MEDINFO',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _scaffoldMessengerKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: pages[_currentIndex],
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              color: Colors.teal.withValues(alpha: 0.06),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _username != null
                        ? 'Compte : $_username (${_isAdmin ? "ADMIN" : (_isPro ? (_canAddMedicine ? "PRO validé" : "PRO en attente") : "USER")})'
                        : 'Mode invité',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isAdmin)
                        TextButton.icon(
                          onPressed: _openAdminScreen,
                          icon: const Icon(Icons.admin_panel_settings, size: 18),
                          label: const Text('Admin'),
                        ),
                      if (_username == null)
                        TextButton.icon(
                          onPressed: _openLogin,
                          icon: const Icon(Icons.login, size: 18),
                          label: const Text('Connexion'),
                        )
                      else
                        TextButton.icon(
                          onPressed: _logout,
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text('Déconnexion'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.medication_outlined),
                  selectedIcon: Icon(Icons.medication),
                  label: 'Médicaments',
                ),
                NavigationDestination(
                  icon: Icon(Icons.smart_toy_outlined),
                  selectedIcon: Icon(Icons.smart_toy),
                  label: 'Assistant IA',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}