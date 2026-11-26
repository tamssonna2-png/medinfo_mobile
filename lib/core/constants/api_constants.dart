class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://medinfo-api.vercel.app/api';

  // Endpoints Auth
  static const String registerEndpoint = '/auth/register/';
  static const String loginEndpoint = '/auth/login/';

  // Endpoints Médicaments
  static const String medicinesEndpoint = '/medicines/';

  // Endpoint Assistant IA
  static const String aiAskEndpoint = '/ai/ask/';

  // Timeout adapté aux appels Gemini + cold start Vercel
  static const Duration requestTimeout = Duration(seconds: 30);
}