class ServerException implements Exception {
  final String message;
  final int? statusCode;

  const ServerException({
    required this.message,
    this.statusCode,
  });

  @override
  String toString() => 'ServerException($statusCode): $message';
}

class NetworkException implements Exception {
  final String message;

  const NetworkException([
    this.message = 'Impossible de joindre le serveur. Vérifiez votre connexion internet.',
  ]);

  @override
  String toString() => 'NetworkException: $message';
}

class UnauthorizedException implements Exception {
  final String message;

  const UnauthorizedException([
    this.message = 'Session expirée ou non autorisée. Veuillez vous reconnecter.',
  ]);

  @override
  String toString() => 'UnauthorizedException: $message';
}