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
