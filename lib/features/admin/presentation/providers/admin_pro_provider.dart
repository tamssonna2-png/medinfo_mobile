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
