import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const String _tokenKey = 'auth_token';
  static const String _usernameKey = 'auth_username';
  static const String _roleKey = 'auth_role';
  static const String _estValideKey = 'auth_est_valide';
  static const String _statutProKey = 'auth_statut_pro';

  Future<void> saveSession({
    required String token,
    required String username,
    required String role,
    bool estValide = false,
    String statutPro = 'NONE',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_usernameKey, username);
    await prefs.setString(_roleKey, role);
    await prefs.setBool(_estValideKey, estValide);
    await prefs.setString(_statutProKey, statutPro);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_usernameKey);
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  Future<bool> getEstValide() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_estValideKey) ?? false;
  }

  Future<String> getStatutPro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_statutProKey) ?? 'NONE';
  }

  /// Retourne `true` uniquement si l'utilisateur a le rôle PRO et est validé.
  Future<bool> isPro() async {
    final role = await getRole();
    final estValide = await getEstValide();
    return role == 'PRO' && estValide;
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_usernameKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_estValideKey);
    await prefs.remove(_statutProKey);
  }
}