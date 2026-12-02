import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_fit/entities/models/temperature/temperature.dart';
import 'package:weather_fit/entities/models/weather/weather.dart';
import 'package:weather_fit/weather/bloc/weather_bloc.dart';
import 'package:weather_fit/weather/ui/populated/five_day_forecast_section.dart';
import 'package:weather_fit/weather/ui/populated/weather_additional_metrics_grid.dart';
import 'package:weather_fit/weather/ui/populated/weather_feels_like_card.dart';
import 'package:weather_fit/weather/ui/populated/weather_hourly_forecast_section.dart';
import 'package:weather_repository/weather_repository.dart';

class WeatherDetailsSection extends StatefulWidget {
  const WeatherDetailsSection({
    required this.weather,
    this.onExpanded,
    this.isStatic = false,
    super.key,
  });

  final Weather weather;
  final VoidCallback? onExpanded;
  final bool isStatic;

  @override
  State<WeatherDetailsSection> createState() => _WeatherDetailsSectionState();
}

class _WeatherDetailsSectionState extends State<WeatherDetailsSection>
    with SingleTickerProviderStateMixin {
  late bool _isExpanded;
  bool _isFiveDayForecastExpanded = false;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isStatic;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherBloc, WeatherState>(
      builder: (BuildContext context, WeatherState state) {
        // Try to get "current" data from the first hour of forecast if
        // the main weather object is missing metrics.
        final ForecastItemDomain? currentHour =
            state.dailyForecast?.forecast.firstOrNull;

        final Weather weatherToUse = widget.weather.copyWith(
          feelsLike:
              widget.weather.feelsLike ??
              (currentHour?.feelsLike != null
                  ? Temperature(value: currentHour!.feelsLike!)
                  : null),
          humidity: widget.weather.humidity ?? currentHour?.humidity,
          windSpeed: widget.weather.windSpeed ?? currentHour?.windSpeed,
          uvIndex: widget.weather.uvIndex ?? currentHour?.uvIndex,
          visibility: widget.weather.visibility ?? currentHour?.visibility,
          cloudCover: widget.weather.cloudCover ?? currentHour?.cloudCover,
          pressure: widget.weather.pressure ?? currentHour?.pressure,
          dewPoint: widget.weather.dewPoint ?? currentHour?.dewPoint,
        );

        final Widget fiveDayForecast = FiveDayForecastSection(
          dailyForecast: state.fiveDayForecast,
          temperatureUnits: state.temperatureUnits,
        );

        final Widget detailsContent = Column(
          children: <Widget>[
            WeatherFeelsLikeCard(weather: weatherToUse),
            const SizedBox(height: 16),
            const WeatherHourlyForecastSection(),
            const SizedBox(height: 16),
            WeatherAdditionalMetricsGrid(weather: weatherToUse),
            const SizedBox(height: 4),
            if (widget.isStatic)
              fiveDayForecast
            else ...<Widget>[
              OutlinedButton.icon(
                onPressed: _toggleFiveDayForecast,
                icon: Icon(
                  _isFiveDayForecastExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                ),
                label: Text(translate('weather.five_day_forecast_button')),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: _isFiveDayForecastExpanded
                    ? Padding(
                        padding: const EdgeInsets.only(top: 16.0),
                        child: fiveDayForecast,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        );

        if (widget.isStatic) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0, bottom: 16.0, top: 8.0),
            child: detailsContent,
          );
        } else {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0, bottom: 16.0),
            child: Column(
              children: <Widget>[
                OutlinedButton(
                  onPressed: _toggleExpanded,
                  child: Text(translate('weather.details_button')),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: _isExpanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: 24.0),
                          child: detailsContent,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });

    if (_isExpanded) {
      widget.onExpanded?.call();
    }
  }

  void _toggleFiveDayForecast() {
    setState(() {
      _isFiveDayForecastExpanded = !_isFiveDayForecastExpanded;
    });

    if (_isFiveDayForecastExpanded) {
      // Re-trigger the scroll if we're in wide screen mode.
      widget.onExpanded?.call();
    }
  }
}
