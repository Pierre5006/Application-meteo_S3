import 'package:flutter/foundation.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

enum WeatherStatus { initial, loading, success, error }

class WeatherController extends ChangeNotifier {
  final WeatherService _service;
  WeatherStatus _status = WeatherStatus.initial;
  WeatherModel? _weather;
  String _errorMessage = '';
  final List<String> _searchHistory = [];

  // 🔒 Flags de sécurité
  bool _isFetching = false;   // empêche requêtes concurrentes
  bool _disposed = false;     // empêche notifyListeners après dispose

  WeatherController(this._service);

  WeatherStatus get status => _status;
  WeatherModel? get weather => _weather;
  String get errorMessage => _errorMessage;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);
  bool get isLoading => _status == WeatherStatus.loading;
  bool get hasData => _status == WeatherStatus.success && _weather != null;
  bool get hasError => _status == WeatherStatus.error;

  Future<void> fetchWeather(String city) async {
    // 🔒 Anti-concurrence : si une requête est déjà en cours, on ignore
    if (_isFetching) return;

    final query = city.trim();
    if (query.isEmpty) {
      _errorMessage = 'Veuillez entrer un nom de ville.';
      _status = WeatherStatus.error;
      _safeNotify();
      return;
    }

    _isFetching = true;
    _status = WeatherStatus.loading;
    _errorMessage = '';
    _safeNotify();

    try {
      final result = await _service.fetchWeather(query);
      if (_disposed) return; // 🔒 sécurité post-dispose
      _weather = result;
      _status = WeatherStatus.success;
      _updateHistory(query);
    } catch (e) {
      if (_disposed) return;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _status = WeatherStatus.error;
    } finally {
      _isFetching = false;
      _safeNotify(); // 🔒 TOUJOURS notifié, même en cas d'erreur
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  void _updateHistory(String city) {
    final capitalized =
        city[0].toUpperCase() + city.substring(1).toLowerCase();
    if (_searchHistory.contains(capitalized)) {
      _searchHistory.remove(capitalized);
    }
    _searchHistory.insert(0, capitalized);
    if (_searchHistory.length > 5) {
      _searchHistory.removeLast();
    }
  }

  @override
  void dispose() {
    _disposed = true; // 🔒 bloque tout notifyListeners futur
    _service.dispose();
    super.dispose();
  }
}