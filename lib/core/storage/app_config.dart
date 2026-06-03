import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

/// URL da API (não exibida ao usuário).
///
/// iPhone/Android físico na mesma Wi‑Fi do Mac:
/// `flutter run --dart-define=DEV_API_HOST=10.40.1.73`
///
/// Produção:
/// `flutter run --dart-define=API_BASE_URL=https://sua-api.gov.br`
class AppConfig {
  static const baseUrlKey = 'api_base_url';
  static String? _cachedBaseUrl;

  static const _apiUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');
  static const _devHost =
      String.fromEnvironment('DEV_API_HOST', defaultValue: '');

  /// IP do Mac na Wi‑Fi (só debug em dispositivo físico). Altere se o IP mudar.
  static const _defaultMacHostDebug = '10.40.1.73';

  /// Atualiza a URL salva conforme plataforma / variáveis de build.
  static Future<void> ensureInitialized() async {
    if (_cachedBaseUrl != null) return;
    final prefs = await SharedPreferences.getInstance();
    final url = await resolveBaseUrl();
    _cachedBaseUrl = url;
    final saved = prefs.getString(baseUrlKey);
    if (saved != url) {
      await prefs.setString(baseUrlKey, url);
    }
  }

  static Future<String> baseUrl() async {
    if (_cachedBaseUrl != null) return _cachedBaseUrl!;
    await ensureInitialized();
    return _cachedBaseUrl!;
  }

  static Future<String> resolveBaseUrl() async {
    if (_apiUrl.isNotEmpty) {
      return _apiUrl.trim().replaceAll(RegExp(r'/$'), '');
    }

    final prefs = await SharedPreferences.getInstance();

    // Prioriza URL previamente salva (evita rebuild quando já configurado).
    final saved = prefs.getString(baseUrlKey);
    if (saved != null && saved.isNotEmpty) {
      if (!isPhysicalDevice || !_isUnreachableOnPhysical(saved)) {
        return saved.replaceAll(RegExp(r'/$'), '');
      }
    }

    // iPhone/Android físico: usar IP do Mac na Wi‑Fi (não 127.0.0.1).
    if (kDebugMode && !kIsWeb && isPhysicalDevice) {
      final host = _devHost.isNotEmpty ? _devHost : _defaultMacHostDebug;
      return 'http://$host:8000';
    }

    if (_devHost.isNotEmpty) {
      return 'http://$_devHost:8000';
    }

    if (!kIsWeb && isPhysicalDevice) {
      return _urlPadraoPlataforma();
    }

    return _urlPadraoPlataforma();
  }

  static bool get isPhysicalDevice {
    if (kIsWeb) return false;
    if (Platform.isIOS) {
      final sim = Platform.environment['SIMULATOR_DEVICE_NAME'];
      return sim == null || sim.isEmpty;
    }
    if (Platform.isAndroid) {
      final avd = Platform.environment['ANDROID_AVD'];
      return avd == null || avd.isEmpty;
    }
    return false;
  }

  static bool _isUnreachableOnPhysical(String url) {
    return url.contains('127.0.0.1') ||
        url.contains('localhost') ||
        url.contains('10.0.2.2');
  }

  static String _urlPadraoPlataforma() {
    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (Platform.isAndroid) return 'http://10.0.2.2:8000';
    if (Platform.isIOS) return 'http://127.0.0.1:8000';
    return 'http://127.0.0.1:8000';
  }
}
