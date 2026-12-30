import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  static const String _baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';
  static const Duration _timeout = Duration(seconds: 10);

  final String apiKey;
  final http.Client _client;

  WeatherService({required this.apiKey, http.Client? client})
      : _client = client ?? http.Client();

  Future<WeatherModel> fetchWeather(String city) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) {
      throw Exception('Veuillez entrer un nom de ville.');
    }

    try {
      final url = Uri.parse(
        '$_baseUrl?q=${Uri.encodeComponent(trimmed)}'
        '&appid=$apiKey&units=metric&lang=fr',
      );

      // 🔒 Timeout : empêche l'attente infinie
      final response = await _client.get(url).timeout(_timeout);

      // 🔒 Vérifie que le serveur renvoie bien du JSON
      final contentType = response.headers['content-type'] ?? '';
      if (!contentType.contains('application/json')) {
        throw Exception(
          'Réponse invalide du serveur (attendu JSON).',
        );
      }

      switch (response.statusCode) {
        case 200:
          final jsonData =
              json.decode(response.body) as Map<String, dynamic>;
          return WeatherModel.fromJson(jsonData);
        case 401:
          throw Exception(
            'Clé API invalide. Vérifiez votre configuration.',
          );
        case 404:
          throw Exception(
            'Ville "$trimmed" introuvable. Vérifiez l\'orthographe.',
          );
        case 429:
          throw Exception(
            'Limite de requêtes atteinte. Réessayez plus tard.',
          );
        default:
          throw Exception('Erreur serveur (${response.statusCode}).');
      }
    } on TimeoutException {
      throw Exception(
        'Délai d\'attente dépassé. Vérifiez votre connexion.',
      );
    } on SocketException {
      throw Exception(
        'Pas de connexion internet. Vérifiez votre réseau.',
      );
    } on HttpException {
      throw Exception(
        'Erreur de communication avec le serveur.',
      );
    } on FormatException {
      throw Exception('Données reçues invalides.');
    } on Exception {
      // Déjà formatée par nos soins → on relance tel quel
      rethrow;
    } catch (e) {
      // Filet de sécurité ultime (jamais atteint en théorie)
      throw Exception('Erreur inattendue: $e');
    }
  }

  void dispose() => _client.close();
}