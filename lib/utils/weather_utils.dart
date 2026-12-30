import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeatherUtils {
  WeatherUtils._();

  static List<Color> getGradientColors(String iconCode) {
    if (iconCode.contains('01')) {
      return [const Color(0xFFFFC078), const Color(0xFFE76F51)];
    }
    if (iconCode.contains('04')) {
      return [const Color(0xFF78909C), const Color(0xFF37474F)];
    }
    if (iconCode.contains('10')) {
      return [const Color(0xFF546E7A), const Color(0xFF1C313A)];
    }
    if (iconCode.contains('n')) {
      return [const Color(0xFF1A237E), const Color(0xFF000051)];
    }
    return [const Color(0xFFF4A261), const Color(0xFFC65D3B)];
  }

  static String getWeatherEmoji(String iconCode) {
    if (iconCode.contains('01')) return '☀️';
    if (iconCode.contains('02')) return '⛅';
    if (iconCode.contains('03') || iconCode.contains('04')) return '☁️';
    if (iconCode.contains('09') || iconCode.contains('10')) return '🌧️';
    if (iconCode.contains('11')) return '⛈️';
    if (iconCode.contains('13')) return '❄️';
    if (iconCode.contains('50')) return '🌫️';
    return '🌤️';
  }

  static String formatTemp(double temp) => '${temp.round()}°C';

  static String formatTime(DateTime dt) => DateFormat('HH:mm').format(dt);

  static String formatDate(DateTime dt) =>
      DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(dt);

  static String capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1).toLowerCase()}';

  static String getWindDirection(int degree) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    final index = ((degree / 45).round()) % 8;
    return directions[index];
  }
}
