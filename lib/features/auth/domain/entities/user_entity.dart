class UserEntity {
  final int id;
  final String username;
  final String email;
  final String role;
  final String token;
  final bool estValide;
  final String statutPro;

  const UserEntity({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    required this.token,
    this.estValide = false,
    this.statutPro = 'NONE',
  });

  bool get isPro => role == 'PRO';

  bool get canAddMedicine => isPro && estValide;
}