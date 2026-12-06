import 'dart:convert' as convert;
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:weather_fit/data/data_sources/local/local_data_source.dart';
import 'package:weather_fit/data/repositories/outfit_repository.dart';
import 'package:weather_fit/entities/enums/temperature_units.dart';
import 'package:weather_fit/entities/models/weather/weather.dart';
import 'package:weather_fit/extensions/build_context_extensions.dart' as type;
import 'package:weather_fit/res/constants/constants.dart' as constants;
import 'package:weather_fit/res/extensions/double_extension.dart';
import 'package:weather_fit/res/home_widget_keys.dart';
import 'package:weather_fit/services/forecast_aggregation_service.dart';
import 'package:weather_fit/services/home_widget_service.dart';
import 'package:weather_repository/weather_repository.dart';

class HomeWidgetServiceImpl implements HomeWidgetService {
  const HomeWidgetServiceImpl();

  static const MethodChannel _widgetChannel = MethodChannel(
    constants.kHomeWidgetMethodChannel,
  );

  @override
  Future<void> setAppGroupId(String appGroupId) {
    if (_isWidgetUnsupported) {
      return Future<void>.value();
    } else if (Platform.isMacOS) {
      debugPrint(
        'HomeWidgetService setAppGroupId: macOS channel call '
        '(appGroupId=$appGroupId).',
      );
      return _widgetChannel.invokeMethod<void>(
        constants.kSetAppGroupIdMethod,
        <String, String>{constants.kAppGroupIdArgKey: appGroupId},
      );
    } else {
      return HomeWidget.setAppGroupId(appGroupId);
    }
  }

  @override
  Future<bool?> saveWidgetData<T>(String id, T? data) {
    if (_isWidgetUnsupported) {
      return Future<bool>.value(false);
    } else if (Platform.isMacOS) {
      debugPrint(
        'HomeWidgetService saveWidgetData: macOS channel call '
        '(key=$id, type=${data.runtimeType}).',
      );
      return _widgetChannel.invokeMethod<bool>(
        constants.kSaveWidgetDataMethod,
        <String, Object?>{
          'key': id,
          'value': data,
          constants.kAppGroupIdArgKey: constants.kAppleAppGroupId,
        },
      );
    } else {
      return HomeWidget.saveWidgetData<T>(id, data);
    }
  }

  @override
  Future<bool?> updateWidget({
    String? name,
    String? androidName,
    String? iOSName,
    String? qualifiedAndroidName,
  }) async {
    if (_isWidgetUnsupported) {
      return false;
    } else if (Platform.isMacOS) {
      debugPrint('HomeWidgetService updateWidget: macOS channel call.');
      return _widgetChannel.invokeMethod<bool>(constants.kUpdateWidgetMethod);
    } else {
      bool? result;
      if (!type.isWearDevice) {
        try {
          result = await HomeWidget.updateWidget(
            name: name,
            iOSName: iOSName,
            androidName: androidName,
            qualifiedAndroidName: qualifiedAndroidName,
          );
        } catch (e) {
          debugPrint('HomeWidget.updateWidget error: $e');
        }
      }

      if (kIsWeb) {
        // Web does not support native widgets or tiles.
      } else if (Platform.isAndroid) {
        try {
          const MethodChannel deviceChannel = MethodChannel(
            constants.kDeviceMethodChannel,
          );
          await deviceChannel.invokeMethod<void>(constants.kUpdateTileMethod);
          debugPrint(
            'HomeWidgetService updateWidget: tile updated via device channel.',
          );
        } catch (e) {
          debugPrint('HomeWidgetService updateWidget error updating tile: $e');
        }
      } else {
        // Other platforms do not require tile channel call.
      }
      return result ?? true;
    }
  }

  @override
  Future<void> updateHomeWidget({
    required LocalDataSource localDataSource,
    required Weather weather,
    required DailyForecastDomain forecast,
    required OutfitRepository outfitRepository,
  }) async {
    debugPrint(
      'HomeWidgetService updateHomeWidget: start '
      '(location=${weather.location}, '
      'forecastItems=${forecast.forecast.length}).',
    );
    final String savedLanguageIsoCode = localDataSource.getLanguageIsoCode();

    final TemperatureUnits units = weather.temperatureUnits;

    final String outfitRecommendation = outfitRepository
        .getOutfitRecommendation(weather);

    final List<String> outfitFilePaths = await outfitRepository
        .downloadAndSaveImages(weather);

    // Set app group ID.
    await setAppGroupId(constants.kAppleAppGroupId);

    await saveWidgetData<String>(
      HomeWidgetKey.textLastUpdated.stringValue,
      weather.getFormattedLastUpdatedDateTime(savedLanguageIsoCode),
    );

    // Save data.
    await saveWidgetData<String>(
      HomeWidgetKey.textEmoji.stringValue,
      weather.emoji,
    );

    await saveWidgetData<String>(
      HomeWidgetKey.textLocation.stringValue,
      weather.locationName,
    );

    await saveWidgetData<double>(
      HomeWidgetKey.locationLatitude.stringValue,
      weather.location.latitude,
    );

    await saveWidgetData<double>(
      HomeWidgetKey.locationLongitude.stringValue,
      weather.location.longitude,
    );

    await saveWidgetData<String>(
      HomeWidgetKey.temperatureUnit.stringValue,
      weather.temperatureUnits.name,
    );

    await saveWidgetData<int>(
      HomeWidgetKey.widgetUpdateFrequency.stringValue,
      localDataSource.getWidgetUpdateFrequency(),
    );

    await saveWidgetData<String>(
      HomeWidgetKey.textTemperature.stringValue,
      weather.formattedTemperature,
    );

    await saveWidgetData<String>(
      HomeWidgetKey.textRecommendation.stringValue,
      outfitRecommendation,
    );

    // Save weather code for background color mapping.
    await saveWidgetData<int>(
      HomeWidgetKey.weatherCode.stringValue,
      weather.code,
    );

    await saveWidgetData<bool>(
      HomeWidgetKey.isWeatherBackgroundEnabled.stringValue,
      localDataSource.isWeatherBackgroundEnabled(),
    );

    // The image feature is temporarily disabled.
    // For now, we take the first path if multiple are available.
    await saveWidgetData<String>(
      HomeWidgetKey.imageWeather.stringValue,
      outfitFilePaths.firstOrNull ?? '',
    );

    // Filter the forecast to send only the data the widget needs.
    final List<ForecastItemDomain> filteredForecastItems =
        _filterForecastForWidget(forecast.forecast);

    // Convert forecast temperatures to the correct unit.
    final List<ForecastItemDomain> convertedForecastItems =
        filteredForecastItems.map((ForecastItemDomain item) {
          final double convertedTemp = units.isFahrenheit
              ? item.temperature.toFahrenheit()
              : item.temperature;

          return ForecastItemDomain(
            time: item.time,
            temperature: convertedTemp,
            weatherCode: item.weatherCode,
            feelsLike: item.feelsLike,
            humidity: item.humidity,
            windSpeed: item.windSpeed,
            uvIndex: item.uvIndex,
            visibility: item.visibility,
            cloudCover: item.cloudCover,
            pressure: item.pressure,
            dewPoint: item.dewPoint,
          );
        }).toList();

    final DailyForecastDomain filteredForecast = DailyForecastDomain(
      forecast: convertedForecastItems,
    );
    final String forecastData = convert.jsonEncode(filteredForecast.toJson());

    await saveWidgetData<String>(
      HomeWidgetKey.forecastData.stringValue,
      forecastData,
    );

    // Update the widget.
    await updateWidget(
      iOSName: constants.kIosWidgetName,
      androidName: constants.kAndroidWidgetName,
      qualifiedAndroidName: constants.kQualifiedAndroidWidgetName,
    );

    debugPrint('HomeWidgetService updateHomeWidget: completed.');
  }

  @override
  Future<void> requestPinWidget({
    String? name,
    String? androidName,
    String? qualifiedAndroidName,
  }) {
    if (!kIsWeb && Platform.isAndroid && !type.isWearDevice) {
      return HomeWidget.requestPinWidget(
        name: name,
        androidName: androidName,
        qualifiedAndroidName: qualifiedAndroidName,
      );
    } else {
      // macOS widgets in Notification Center don't have a "pin" mechanism.
      // The user must add the widget manually from Notification Center
      // settings.
      return Future<void>.value();
    }
  }

  /// Filters the full forecast list to a few essential time points for the
  /// widget to avoid exceeding data size limits for `saveWidgetData`.
  List<ForecastItemDomain> _filterForecastForWidget(
    List<ForecastItemDomain> fullForecast,
  ) {
    return aggregateForecastItems(fullForecast);
  }

  bool get _isWidgetUnsupported => kIsWeb;
}
