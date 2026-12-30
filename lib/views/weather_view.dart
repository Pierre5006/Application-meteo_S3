import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../controllers/weather_controller.dart';
import '../utils/app_theme.dart';
import '../utils/weather_utils.dart';
import '../widgets/glass_container.dart';
import '../widgets/tap_scale.dart';
import '../widgets/weather_widgets.dart';

class WeatherView extends StatefulWidget {
  const WeatherView({super.key});

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onSearch(WeatherController controller) {
    final city = _searchController.text.trim();
    if (city.isEmpty) return;
    FocusScope.of(context).unfocus();
    controller.fetchWeather(city);
    _fadeController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherController>(
      builder: (context, controller, _) {
        final weather = controller.weather;
        final gradientColors = weather != null
            ? WeatherUtils.getGradientColors(weather.iconCode)
            : const [Color(0xFFF4A261), Color(0xFFC65D3B)];

        return Scaffold(
          body: AnimatedContainer(
            duration: AppDuration.slow,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradientColors,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(controller),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: WeatherSearchBar(
                      controller: _searchController,
                      onSearch: (_) => _onSearch(controller),
                      suggestions: controller.searchHistory,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSearchButton(controller),
                  const SizedBox(height: AppSpacing.xl),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: AppDuration.normal,
                      child: _buildContent(controller),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ───────────────────────────── En-tête ─────────────────────────────
  Widget _buildHeader(WeatherController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          const Icon(Icons.wb_sunny, color: Colors.white, size: 28),
          const SizedBox(width: AppSpacing.sm),
          const Text(
            'Application Météo',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          if (controller.hasData)
            TapScale(
              onTap: () => _onSearch(controller),
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: Icon(Icons.refresh, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  // ───────────────────────────── Bouton recherche ─────────────────────────────
  Widget _buildSearchButton(WeatherController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: SizedBox(
        width: double.infinity,
        child: TapScale(
          onTap: () => _onSearch(controller),
          child: ElevatedButton.icon(
            onPressed: null,
            icon: const Icon(Icons.search),
            label: const Text('Obtenir la météo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.25),
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.white.withOpacity(0.25),
              disabledForegroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: Colors.white.withOpacity(0.3)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ───────────────────────────── Contenu dynamique ─────────────────────────────
  Widget _buildContent(WeatherController controller) {
    switch (controller.status) {
      case WeatherStatus.initial:
        return const WeatherInitialWidget();
      case WeatherStatus.loading:
        return const WeatherLoadingWidget();
      case WeatherStatus.error:
        return WeatherErrorWidget(
          message: controller.errorMessage,
          onRetry: () => _onSearch(controller),
        );
      case WeatherStatus.success:
        return FadeTransition(
          opacity: _fadeAnimation,
          child: _WeatherDataView(weather: controller.weather!),
        );
    }
  }
}

// ═════════════════════════════════════════════════════════════
// Vue des données météo (sections principales + grille)
// ═════════════════════════════════════════════════════════════
class _WeatherDataView extends StatelessWidget {
  final dynamic weather;

  const _WeatherDataView({required this.weather});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: [
          _buildMainSection(),
          const SizedBox(height: AppSpacing.lg),
          _buildDetailGrid(),
          const SizedBox(height: AppSpacing.lg),
          _buildSunSection(),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  // ───────────────────────────── Section principale ─────────────────────────────
  Widget _buildMainSection() {
    return GlassContainer(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      radius: AppRadius.xl,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.location_on, color: Colors.white70, size: 18),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '${weather.cityName}, ${weather.country}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            WeatherUtils.formatDate(DateTime.now()),
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                WeatherUtils.getWeatherEmoji(weather.iconCode),
                style: const TextStyle(fontSize: 56),
              ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),
              const SizedBox(width: AppSpacing.sm),
              Text(
                WeatherUtils.formatTemp(weather.temperature),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 64,
                  fontWeight: FontWeight.w200,
                  height: 1,
                ),
              ),
            ],
          ),
          Text(
            'Ressenti ${WeatherUtils.formatTemp(weather.feelsLike)}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              WeatherUtils.capitalize(weather.description),
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.arrow_downward, color: Colors.white70, size: 16),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Min ${WeatherUtils.formatTemp(weather.tempMin)}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(width: AppSpacing.lg),
              const Icon(Icons.arrow_upward, color: Colors.white70, size: 16),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Max ${WeatherUtils.formatTemp(weather.tempMax)}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0);
  }

  // ───────────────────────────── Grille de détails ─────────────────────────────
  Widget _buildDetailGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.05,
      children: [
        WeatherDetailCard(
          icon: Icons.water_drop,
          label: 'Humidité',
          value: '${weather.humidity}%',
          iconColor: Colors.lightBlueAccent,
          animationDelay: const Duration(milliseconds: 80),
        ),
        WeatherDetailCard(
          icon: Icons.air,
          label: 'Vent',
          value:
              '${weather.windSpeed.toStringAsFixed(1)} m/s ${WeatherUtils.getWindDirection(weather.windDegree)}',
          iconColor: Colors.greenAccent,
          animationDelay: const Duration(milliseconds: 160),
        ),
        WeatherDetailCard(
          icon: Icons.compress,
          label: 'Pression',
          value: '${weather.pressure} hPa',
          iconColor: Colors.purpleAccent,
          animationDelay: const Duration(milliseconds: 240),
        ),
        WeatherDetailCard(
          icon: Icons.visibility,
          label: 'Visibilité',
          value: '${(weather.visibility / 1000).toStringAsFixed(1)} km',
          iconColor: Colors.amberAccent,
          animationDelay: const Duration(milliseconds: 320),
        ),
      ],
    );
  }

  // ───────────────────────────── Lever / coucher du soleil ─────────────────────────────
  Widget _buildSunSection() {
    return GlassContainer(
      padding: const EdgeInsets.all(AppSpacing.lg),
      radius: AppRadius.lg,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildSunInfo(
            Icons.wb_twilight,
            'Lever du soleil',
            WeatherUtils.formatTime(weather.sunrise),
          ),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.3)),
          _buildSunInfo(
            Icons.nights_stay,
            'Coucher du soleil',
            WeatherUtils.formatTime(weather.sunset),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms, duration: 400.ms);
  }

  Widget _buildSunInfo(IconData icon, String label, String time) {
    return Column(
      children: [
        Icon(icon, color: Colors.orangeAccent, size: 28),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
        ),
        Text(
          time,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
