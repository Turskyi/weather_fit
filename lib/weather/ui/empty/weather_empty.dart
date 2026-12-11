import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_fit/extensions/build_context_extensions.dart';
import 'package:weather_fit/settings/bloc/settings_bloc.dart';
import 'package:weather_fit/weather/ui/empty/weather_empty_default_layout.dart';
import 'package:weather_fit/weather/ui/empty/weather_empty_extra_small_layout.dart';
import 'package:weather_repository/weather_repository.dart';

class WeatherEmpty extends StatefulWidget {
  const WeatherEmpty({super.key});

  @override
  State<WeatherEmpty> createState() => _WeatherEmptyState();
}

class _WeatherEmptyState extends State<WeatherEmpty> {
  @override
  Widget build(BuildContext context) {
    final bool isExtraSmallScreen = context.isExtraSmallScreen;
    return Center(
      child: BlocListener<SettingsBloc, SettingsState>(
        // `listenWhen` is crucial for performance:
        // Only call the listener if the language property has actually changed.
        listenWhen: _shouldRebuildOnLanguageChange,
        listener: _settingsStateListener,
        child: isExtraSmallScreen
            ? WeatherEmptyExtraSmallLayout(key: widget.key)
            : WeatherEmptyDefaultLayout(key: widget.key),
      ),
    );
  }

  /// [_shouldRebuildOnLanguageChange] is crucial for performance:
  /// Only call the listener if the language property has actually changed.
  bool _shouldRebuildOnLanguageChange(
    SettingsState previousState,
    SettingsState currentState,
  ) {
    final String languageCode = LocalizedApp.of(
      context,
    ).delegate.currentLocale.languageCode;

    final Language currentLanguage = Language.fromIsoLanguageCode(languageCode);
    return previousState.language != currentState.language ||
        currentLanguage != currentState.language;
  }

  void _settingsStateListener(BuildContext _, SettingsState _) {
    setState(() {});
  }
}
