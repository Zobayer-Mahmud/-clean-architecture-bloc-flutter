import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get tmdbApiKey => dotenv.env['TMDB_API_KEY'] ?? '';
  static String get tmdbReadAccessToken => dotenv.env['TMDB_READ_ACCESS_TOKEN'] ?? '';
}