import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get appName => dotenv.env['APP_NAME'] ?? 'GruaNow';
  static String get baseUrl => dotenv.env['BASE_URL'] ?? 'http://10.0.2.2:8000';
}