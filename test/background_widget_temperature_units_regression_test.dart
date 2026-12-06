import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_fit/data/data_sources/local/local_data_source.dart';
import 'package:weather_fit/entities/enums/temperature_units.dart';
import 'package:weather_fit/entities/models/weather/weather.dart';
import 'package:weather_repository/weather_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Background Widget Temperature Units '
      'Regression Test', () {
    test('Weather.fromRepository respects saved '
        'Fahrenheit units from LocalDataSource', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'temperature_units': TemperatureUnits.fahrenheit.name,
      });
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final LocalDataSource localDataSource = LocalDataSource(preferences);

      final TemperatureUnits savedUnits = localDataSource.getTemperatureUnits();
      expect(savedUnits, TemperatureUnits.fahrenheit);

      const WeatherDomain domainWeather = WeatherDomain(
        condition: WeatherCondition.clear,
        location: Location(
          latitude: 40.7128,
          longitude: -74.006,
          locale: 'en',
          name: 'New York',
          countryCode: 'US',
          country: 'United States',
          province: '',
        ),
        temperature: 20.0,
        weatherCode: 0,
        description: 'Clear',
        locale: 'en',
        countryCode: 'US',
      );

      final Weather weather = Weather.fromRepository(
        domainWeather,
        units: savedUnits,
      );

      expect(weather.temperatureUnits, TemperatureUnits.fahrenheit);
      expect(weather.temperature.value, 68.0);
      expect(weather.formattedTemperature, '68°F');
    });
  });
}
