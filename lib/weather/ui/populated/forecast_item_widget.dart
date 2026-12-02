import 'package:flutter_translate/flutter_translate.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_fit/entities/enums/temperature_units.dart';
import 'package:weather_fit/res/extensions/double_extension.dart';
import 'package:weather_fit/res/extensions/weather_code_extension.dart';
import 'package:weather_repository/weather_repository.dart';

class ForecastItemWidget extends StatelessWidget {
  const ForecastItemWidget({
    required this.item,
    required this.temperatureUnits,
    super.key,
  });

  final ForecastItemDomain item;
  final TemperatureUnits temperatureUnits;

  String _getDay(DateTime itemDate) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime tomorrow = DateTime(now.year, now.month, now.day + 1);
    final DateTime itemDay = DateTime(
      itemDate.year,
      itemDate.month,
      itemDate.day,
    );

    if (itemDay == today) {
      return translate('weather.today');
    } else if (itemDay == tomorrow) {
      return translate('weather.tomorrow');
    } else {
      return DateFormat.E().format(itemDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    final double temperatureValue = item.temperature;
    final double temperature = temperatureUnits.isCelsius
        ? temperatureValue
        : temperatureValue.toFahrenheit();
    final String unit = temperatureUnits.unitSymbol;

    final DateTime itemDate = DateTime.parse(item.time);
    final String day = _getDay(itemDate);
    final String time = _getTimeOfDay(DateTime.parse(item.time).hour);
    final String temp = '${temperature.round()}°$unit';
    final String emoji = item.weatherCode.toWeatherEmoji;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          day,
          style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(time, style: textTheme.labelMedium),
        const SizedBox(height: 8),
        Text(emoji, style: textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(temp, style: textTheme.labelMedium),
      ],
    );
  }

  String _getTimeOfDay(int hour) {
    if (hour >= 0 && hour < 10) {
      return translate('weather.time_of_day.morning');
    } else if (hour >= 10 && hour < 17) {
      return translate('weather.time_of_day.day');
    } else {
      return translate('weather.time_of_day.evening');
    }
  }
}
