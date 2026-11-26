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
