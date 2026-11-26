#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="lib/features/admin"

mkdir -p \
  "$BASE_DIR/data/datasources" \
  "$BASE_DIR/data/models" \
  "$BASE_DIR/data/repositories" \
  "$BASE_DIR/domain/entities" \
  "$BASE_DIR/domain/repositories" \
  "$BASE_DIR/domain/usecases" \
  "$BASE_DIR/presentation/providers" \
  "$BASE_DIR/presentation/screens" \
  "$BASE_DIR/presentation/widgets"

# 1. Domain - Entity
cat <<'EOF' > "$BASE_DIR/domain/entities/pro_request_entity.dart"
class ProRequestEntity {
  final int id;
  final String username;
  final String email;
  final String role;
  final bool estValide;
  final String statutPro;
  final String statutProLabel;
  final bool isActive;

  const ProRequestEntity({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.estValide,
    required this.statutPro,
    required this.statutProLabel,
    this.isActive = true,
  });
}
EOF

# 2. Domain - Repository
cat <<'EOF' > "$BASE_DIR/domain/repositories/admin_pro_repository.dart"
import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/admin/domain/entities/pro_request_entity.dart';

typedef ProRequestsResult = ({List<ProRequestEntity>? items, Failure? failure});
typedef ProDecisionResult = ({ProRequestEntity? user, Failure? failure});

abstract class AdminProRepository {
  Future<ProRequestsResult> getProRequests({String statut = 'PENDING'});
  Future<ProDecisionResult> approveProRequest(int userId);
  Future<ProDecisionResult> rejectProRequest(int userId);
}
EOF

# 3. Domain - UseCases
cat <<'EOF' > "$BASE_DIR/domain/usecases/get_pro_requests_usecase.dart"
import 'package:medinfo/features/admin/domain/repositories/admin_pro_repository.dart';

class GetProRequestsUseCase {
  final AdminProRepository repository;

  const GetProRequestsUseCase(this.repository);

  Future<ProRequestsResult> call({String statut = 'PENDING'}) {
    return repository.getProRequests(statut: statut);
  }
}
EOF

cat <<'EOF' > "$BASE_DIR/domain/usecases/approve_pro_request_usecase.dart"
import 'package:medinfo/features/admin/domain/repositories/admin_pro_repository.dart';

class ApproveProRequestUseCase {
  final AdminProRepository repository;

  const ApproveProRequestUseCase(this.repository);

  Future<ProDecisionResult> call(int userId) {
    return repository.approveProRequest(userId);
  }
}
EOF

cat <<'EOF' > "$BASE_DIR/domain/usecases/reject_pro_request_usecase.dart"
import 'package:medinfo/features/admin/domain/repositories/admin_pro_repository.dart';

class RejectProRequestUseCase {
  final AdminProRepository repository;

  const RejectProRequestUseCase(this.repository);

  Future<ProDecisionResult> call(int userId) {
    return repository.rejectProRequest(userId);
  }
}
EOF

# 4. Data - Model
cat <<'EOF' > "$BASE_DIR/data/models/pro_request_model.dart"
import 'package:medinfo/features/admin/domain/entities/pro_request_entity.dart';

typedef JsonMap = Map<String, dynamic>;

class ProRequestModel extends ProRequestEntity {
  const ProRequestModel({
    required super.id,
    required super.username,
    required super.email,
    required super.role,
    required super.estValide,
    required super.statutPro,
    required super.statutProLabel,
    super.isActive = true,
  });

  factory ProRequestModel.fromJson(JsonMap json) {
    return ProRequestModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'PRO',
      estValide: json['est_valide'] == true,
      statutPro: json['statut_pro']?.toString() ?? 'PENDING',
      statutProLabel: json['statut_pro_label']?.toString() ?? '',
      isActive: json['is_active'] != false,
    );
  }
}
EOF

# 5. Data - Remote DataSource
cat <<'EOF' > "$BASE_DIR/data/datasources/admin_pro_remote_datasource.dart"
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
    final response = await apiClient.get('/admin/pro-requests/?statut=$statut');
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
    final response = await apiClient.post('/admin/pro-requests/$userId/approve/');
    if (response is JsonMap && response['user'] is Map) {
      return ProRequestModel.fromJson(
        Map<String, dynamic>.from(response['user'] as Map),
      );
    }
    throw const ServerException(message: 'Réponse invalide lors de la validation PRO.');
  }

  @override
  Future<ProRequestModel> rejectProRequest(int userId) async {
    final response = await apiClient.post('/admin/pro-requests/$userId/reject/');
    if (response is JsonMap && response['user'] is Map) {
      return ProRequestModel.fromJson(
        Map<String, dynamic>.from(response['user'] as Map),
      );
    }
    throw const ServerException(message: 'Réponse invalide lors du refus PRO.');
  }
}
EOF

# 6. Data - RepositoryImpl
cat <<'EOF' > "$BASE_DIR/data/repositories/admin_pro_repository_impl.dart"
import 'package:medinfo/core/error/exceptions.dart';
import 'package:medinfo/core/error/failures.dart';
import 'package:medinfo/features/admin/data/datasources/admin_pro_remote_datasource.dart';
import 'package:medinfo/features/admin/domain/repositories/admin_pro_repository.dart';

class AdminProRepositoryImpl implements AdminProRepository {
  final AdminProRemoteDataSource remoteDataSource;

  const AdminProRepositoryImpl({required this.remoteDataSource});

  @override
  Future<ProRequestsResult> getProRequests({String statut = 'PENDING'}) async {
    try {
      final items = await remoteDataSource.getProRequests(statut: statut);
      return (items: items, failure: null);
    } on UnauthorizedException catch (e) {
      return (items: null, failure: UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return (items: null, failure: NetworkFailure(e.message));
    } on ServerException catch (e) {
      return (items: null, failure: ServerFailure(e.message));
    } catch (_) {
      return (
        items: null,
        failure: const ServerFailure('Erreur inattendue lors du chargement des demandes PRO.'),
      );
    }
  }

  @override
  Future<ProDecisionResult> approveProRequest(int userId) async {
    try {
      final user = await remoteDataSource.approveProRequest(userId);
      return (user: user, failure: null);
    } on UnauthorizedException catch (e) {
      return (user: null, failure: UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return (user: null, failure: NetworkFailure(e.message));
    } on ServerException catch (e) {
      return (user: null, failure: ServerFailure(e.message));
    } catch (_) {
      return (
        user: null,
        failure: const ServerFailure('Erreur inattendue lors de la validation du compte PRO.'),
      );
    }
  }

  @override
  Future<ProDecisionResult> rejectProRequest(int userId) async {
    try {
      final user = await remoteDataSource.rejectProRequest(userId);
      return (user: user, failure: null);
    } on UnauthorizedException catch (e) {
      return (user: null, failure: UnauthorizedFailure(e.message));
    } on NetworkException catch (e) {
      return (user: null, failure: NetworkFailure(e.message));
    } on ServerException catch (e) {
      return (user: null, failure: ServerFailure(e.message));
    } catch (_) {
      return (
        user: null,
        failure: const ServerFailure('Erreur inattendue lors du refus du compte PRO.'),
      );
    }
  }
}
EOF

# 7. Presentation - Provider (ChangeNotifier simple sans dépendance externe)
cat <<'EOF' > "$BASE_DIR/presentation/providers/admin_pro_provider.dart"
import 'package:flutter/foundation.dart';
import 'package:medinfo/features/admin/domain/entities/pro_request_entity.dart';
import 'package:medinfo/features/admin/domain/usecases/approve_pro_request_usecase.dart';
import 'package:medinfo/features/admin/domain/usecases/get_pro_requests_usecase.dart';
import 'package:medinfo/features/admin/domain/usecases/reject_pro_request_usecase.dart';

class AdminProProvider extends ChangeNotifier {
  final GetProRequestsUseCase getProRequestsUseCase;
  final ApproveProRequestUseCase approveProRequestUseCase;
  final RejectProRequestUseCase rejectProRequestUseCase;

  AdminProProvider({
    required this.getProRequestsUseCase,
    required this.approveProRequestUseCase,
    required this.rejectProRequestUseCase,
  });

  String _selectedStatut = 'PENDING';
  List<ProRequestEntity> _requests = const [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  String get selectedStatut => _selectedStatut;
  List<ProRequestEntity> get requests => _requests;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> loadRequests({String? statut}) async {
    if (statut != null) {
      _selectedStatut = statut;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getProRequestsUseCase(statut: _selectedStatut);
    _isLoading = false;
    if (result.failure != null) {
      _errorMessage = result.failure!.message;
    } else {
      _requests = result.items ?? const [];
    }
    notifyListeners();
  }

  Future<String?> approve(int userId) async {
    _isSubmitting = true;
    notifyListeners();
    final result = await approveProRequestUseCase(userId);
    _isSubmitting = false;
    notifyListeners();

    if (result.failure != null) {
      return result.failure!.message;
    }
    await loadRequests();
    return null;
  }

  Future<String?> reject(int userId) async {
    _isSubmitting = true;
    notifyListeners();
    final result = await rejectProRequestUseCase(userId);
    _isSubmitting = false;
    notifyListeners();

    if (result.failure != null) {
      return result.failure!.message;
    }
    await loadRequests();
    return null;
  }
}
EOF

# 8. Presentation - Widget
cat <<'EOF' > "$BASE_DIR/presentation/widgets/pro_request_card.dart"
import 'package:flutter/material.dart';
import 'package:medinfo/features/admin/domain/entities/pro_request_entity.dart';

class ProRequestCard extends StatelessWidget {
  final ProRequestEntity request;
  final bool enabled;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const ProRequestCard({
    super.key,
    required this.request,
    required this.enabled,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.medical_services_outlined)),
        title: Text(
          request.username,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${request.email.isNotEmpty ? request.email : "Sans email"} • '
          '${request.statutProLabel.isNotEmpty ? request.statutProLabel : request.statutPro}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Valider',
              icon: const Icon(Icons.check_circle, color: Colors.green),
              onPressed: enabled ? onApprove : null,
            ),
            IconButton(
              tooltip: 'Refuser',
              icon: const Icon(Icons.cancel, color: Colors.red),
              onPressed: enabled ? onReject : null,
            ),
          ],
        ),
      ),
    );
  }
}
EOF

# 9. Presentation - Screen
cat <<'EOF' > "$BASE_DIR/presentation/screens/admin_pro_requests_screen.dart"
import 'package:flutter/material.dart';
import 'package:medinfo/features/admin/presentation/providers/admin_pro_provider.dart';
import 'package:medinfo/features/admin/presentation/widgets/pro_request_card.dart';

class AdminProRequestsScreen extends StatefulWidget {
  final AdminProProvider provider;

  const AdminProRequestsScreen({
    super.key,
    required this.provider,
  });

  @override
  State<AdminProRequestsScreen> createState() => _AdminProRequestsScreenState();
}

class _AdminProRequestsScreenState extends State<AdminProRequestsScreen> {
  static const List<String> _statuts = ['PENDING', 'VERIFIED', 'REJECTED', 'ALL'];

  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_onProviderChanged);
    widget.provider.loadRequests();
  }

  void _onProviderChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProviderChanged);
    super.dispose();
  }

  Future<void> _handleApprove(int userId, String username) async {
    final err = await widget.provider.approve(userId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'Compte PRO de $username validé.'),
      ),
    );
  }

  Future<void> _handleReject(int userId, String username) async {
    final err = await widget.provider.reject(userId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'Compte PRO de $username refusé.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.provider;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration — Comptes PRO'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: p.isSubmitting ? null : () => p.loadRequests(),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: _statuts.map((statut) {
                final selected = p.selectedStatut == statut;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(statut),
                    selected: selected,
                    onSelected: p.isSubmitting
                        ? null
                        : (_) => p.loadRequests(statut: statut),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: p.isLoading
                ? const Center(child: CircularProgressIndicator())
                : p.errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(p.errorMessage!, textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () => p.loadRequests(),
                                child: const Text('Réessayer'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : p.requests.isEmpty
                        ? const Center(child: Text('Aucune demande PRO trouvée.'))
                        : RefreshIndicator(
                            onRefresh: () => p.loadRequests(),
                            child: ListView.builder(
                              itemCount: p.requests.length,
                              itemBuilder: (context, index) {
                                final item = p.requests[index];
                                return ProRequestCard(
                                  request: item,
                                  enabled: !p.isSubmitting,
                                  onApprove: () => _handleApprove(item.id, item.username),
                                  onReject: () => _handleReject(item.id, item.username),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}