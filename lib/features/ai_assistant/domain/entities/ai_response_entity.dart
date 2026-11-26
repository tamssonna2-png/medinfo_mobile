class AiResponseEntity {
  final String reponse;
  final String? medicamentTrouve;
  final String source;
  final String avertissement;

  const AiResponseEntity({
    required this.reponse,
    this.medicamentTrouve,
    required this.source,
    required this.avertissement,
  });
}