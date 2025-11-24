// config/api_config.dart
import 'dart:io' show Platform;

class ApiConfig {
  // Base URL sans préfixe supplémentaire (backend expose directement /api/xxx)
  static const String _rawHost = '8081';
  static String get baseUrlResolved {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:$_rawHost';
    }
    return 'http://localhost:$_rawHost';
  }

  // Endpoints (suffixes) -----------------
  static const String residentsEndpoint = '/api/residents';
  static const String appartementsEndpoint = '/api/appartements';
  static const String etagesEndpoint = '/api/etages';
  static const String residencesEndpoint = '/api/residences';

  static const Duration timeout = Duration(seconds: 60);

  // URLs complètes -----------------------
  static String get residentsUrl => '$baseUrlResolved$residentsEndpoint';
  static String get appartementsUrl => '$baseUrlResolved$appartementsEndpoint';
  static String get etagesUrl => '$baseUrlResolved$etagesEndpoint';
  static String get residencesUrl => '$baseUrlResolved$residencesEndpoint';

  // Headers
  static Map<String, String> getHeaders({String? token}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
}
