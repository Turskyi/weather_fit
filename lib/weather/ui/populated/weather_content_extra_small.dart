import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_fit/data/data_sources/local/local_data_source.dart';
import 'package:weather_fit/entities/models/weather/weather.dart';
import 'package:weather_fit/extensions/build_context_extensions.dart';
import 'package:weather_fit/res/constants/constants.dart' as constants;
import 'package:weather_fit/res/widgets/wear_position_indicator.dart';
import 'package:weather_fit/settings/bloc/settings_bloc.dart';
import 'package:weather_fit/weather/bloc/weather_bloc.dart';
import 'package:weather_fit/weather/ui/populated/wear_forecast_section.dart';
import 'package:weather_fit/weather/ui/populated/wear_info_chip.dart';
import 'package:weather_fit/weather/ui/populated/weather_details_section.dart';
import 'package:weather_fit/weather/ui/widgets/weather_icon.dart';

class WeatherContentExtraSmall extends StatefulWidget {
  const WeatherContentExtraSmall({
    required this.weather,
    required this.listenSettingsStateWhen,
    required this.settingsStateListener,
    required this.child,
    required this.onRefresh,
    this.onSettingsPressed,
    super.key,
  });

  final Weather weather;
  final BlocListenerCondition<SettingsState> listenSettingsStateWhen;
  final BlocWidgetListener<SettingsState> settingsStateListener;
  final Widget child;
  final RefreshCallback onRefresh;
  final VoidCallback? onSettingsPressed;

  @override
  State<WeatherContentExtraSmall> createState() {
    return _WeatherContentExtraSmallState();
  }
}

class _WeatherContentExtraSmallState extends State<WeatherContentExtraSmall> {
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final Weather weather = widget.weather;
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final Color watchForegroundColor = context.watchForegroundColor;
    final TextStyle? cityTextStyle = textTheme.bodySmall?.copyWith(
      color: watchForegroundColor,
    );
    final Color surfaceColor = theme.colorScheme.surfaceContainer;
    final Color iconChipColor = theme.colorScheme.primaryContainer;
    final Color temperatureTextColor = theme.colorScheme.onSurface;
    final String countryCode = weather.countryCode.toLowerCase();
    const double infoBoxSize = 40.0;
    final BorderRadius infoBoxRadius = BorderRadius.circular(14.0);
    final EdgeInsets contentPadding = EdgeInsets.fromLTRB(
      context.wearHorizontalPadding,
      math.max(MediaQuery.paddingOf(context).top + 8, 20),
      context.wearHorizontalPadding,
      context.wearBottomPadding + 12,
    );

    return WearPositionIndicator(
      controller: _scrollController,
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        clipBehavior: Clip.none,
        padding: contentPadding,
        child: Column(
          children: <Widget>[
            if (widget.onSettingsPressed != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Tooltip(
                  message: translate('settings.title'),
                  child: Material(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: SizedBox.square(
                      dimension: 30.0,
                      child: InkWell(
                        onTap: widget.onSettingsPressed,
                        child: Icon(
                          Icons.settings,
                          color: theme.colorScheme.onSurface,
                          size: 18.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Center(child: widget.child),
            const SizedBox(height: 10),
            if (weather.wasUpdated)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wearHorizontalPadding * 0.4,
                ),
                child: Align(
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        WearInfoChip(
                          size: infoBoxSize,
                          radius: infoBoxRadius,
                          color: iconChipColor,
                          child: WeatherIcon(condition: weather.condition),
                        ),
                        const SizedBox(width: 12),
                        WearInfoChip(
                          size: infoBoxSize,
                          radius: infoBoxRadius,
                          color: surfaceColor,
                          child: Text(
                            weather.formattedTemperature,
                            style: textTheme.labelMedium?.copyWith(
                              color: temperatureTextColor,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 180),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (countryCode.isNotEmpty)
                        SvgPicture.network(
                          '${constants.kCountryFlagsBaseUrl}$countryCode.svg',
                          height: cityTextStyle?.fontSize,
                          errorBuilder:
                              (BuildContext _, Object error, StackTrace _) {
                                debugPrint(
                                  'Error in `WeatherContentExtraSmall`:\n'
                                  'Failed to load country flag for country '
                                  'code "$countryCode".\n$error.',
                                );
                                return const SizedBox();
                              },
                        ),
                      if (countryCode.isNotEmpty) const SizedBox(width: 6),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: BlocListener<SettingsBloc, SettingsState>(
                            listenWhen: widget.listenSettingsStateWhen,
                            listener: widget.settingsStateListener,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  weather.locationName,
                                  textAlign: TextAlign.center,
                                  style: cityTextStyle,
                                ),
                                if (weather.location.name.isNotEmpty)
                                  Text(
                                    weather.location.coordinatesDisplay,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          fontSize: 8,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.6),
                                        ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        iconSize: 16,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: BlocBuilder<WeatherBloc, WeatherState>(
                          builder: (BuildContext context, WeatherState state) {
                            final bool isFavourite = context
                                .read<LocalDataSource>()
                                .isFavouriteLocation(weather.location);
                            return Icon(
                              isFavourite ? Icons.star : Icons.star_border,
                              color: isFavourite
                                  ? Colors.amber
                                  : watchForegroundColor,
                            );
                          },
                        ),
                        onPressed: () => _onToggleFavouritePressed(weather),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  BlocBuilder<SettingsBloc, SettingsState>(
                    builder: (BuildContext _, SettingsState state) {
                      final String lastUpdatedDateTime = weather
                          .getFormattedLastUpdatedDateTime(state.locale);
                      final String label = weather.neverUpdated
                          ? lastUpdatedDateTime
                          : '${translate('last_updated_on_label')}\n'
                                '$lastUpdatedDateTime';

                      return FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            color: watchForegroundColor,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      weather.translatedWeatherDescription,
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: watchForegroundColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const WearForecastSection(),
            if (weather.wasUpdated)
              WeatherDetailsSection(
                key: ValueKey<String>(
                  '${weather.location.latitude}${weather.location.longitude}',
                ),
                weather: weather,
                isStatic: true,
              ),
            BlocBuilder<WeatherBloc, WeatherState>(
              builder: (BuildContext context, WeatherState state) {
                if (state.isNotLoading) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: ElevatedButton(
                      onPressed: widget.onRefresh,
                      child: Text(
                        translate('weather.check_latest_button'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                } else {
                  return const SizedBox();
                }
              },
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>
  _onToggleFavouritePressed(Weather weather) {
    final LocalDataSource localDataSource = context.read<LocalDataSource>();
    final bool isFavourite = localDataSource.isFavouriteLocation(
      weather.location,
    );
    context.read<WeatherBloc>().add(ToggleFavouriteEvent(weather.location));
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: const StadiumBorder(),
        margin: EdgeInsets.fromLTRB(32, 0, 32, context.wearBottomPadding + 8),
        content: Text(
          isFavourite
              ? translate('location_removed')
              : translate('location_saved'),
          textAlign: TextAlign.center,
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
