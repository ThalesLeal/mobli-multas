import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

/// URL da API configurada automaticamente (sem exibir ao usuário).
///
/// Produção: defina no build:
/// `flutter run --dart-define=API_BASE_URL=https://sua-api.gov.br`
class AppConfig {
  static const baseUrlKey = 'api_base_url';

  static const _envUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');

  /// Garante URL salva na primeira execução.
  static Future<void> ensureInitialized() async {
    final prefs = await SharedPreferences.getInstance();
    final atual = prefs.getString(baseUrlKey);
    if (atual == null || atual.isEmpty) {
      await prefs.setString(baseUrlKey, _urlPadraoPlataforma());
    }
  }

  static Future<String> baseUrl() async {
    await ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(baseUrlKey) ?? _urlPadraoPlataforma();
  }

  static String _urlPadraoPlataforma() {
    if (_envUrl.isNotEmpty) return _envUrl;

    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (Platform.isAndroid) return 'http://10.0.2.2:8000';
    if (Platform.isIOS) return 'http://127.0.0.1:8000';
    return 'http://127.0.0.1:8000';
  }
}
