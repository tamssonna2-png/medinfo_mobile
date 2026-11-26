import 'package:medinfo/features/auth/domain/entities/user_entity.dart';

typedef JsonMap = Map<String, dynamic>;

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.username,
    required super.email,
    required super.role,
    required super.token,
    super.estValide = false,
    super.statutPro = 'NONE',
  });

  factory UserModel.fromJson(JsonMap json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'USER',
      token: json['token']?.toString() ?? '',
      estValide: json['est_valide'] == true,
      statutPro: json['statut_pro']?.toString() ?? 'NONE',
    );
  }

  JsonMap toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'role': role,
      'token': token,
      'est_valide': estValide,
      'statut_pro': statutPro,
    };
  }
}