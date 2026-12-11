import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_fit/settings/bloc/settings_bloc.dart';
import 'package:weather_fit/settings/ui/widgets/settings_page_default_layout.dart';
import 'package:weather_fit/weather/bloc/weather_bloc.dart';
import 'package:weather_repository/weather_repository.dart';

import 'helpers/flutter_translate_test_utils.dart';
import 'helpers/mocks/mock_blocs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalizationDelegate localizationDelegate;
  late MockSettingsBloc settingsBloc;
  late MockWeatherBloc weatherBloc;

  setUpAll(() async {
    localizationDelegate = await setUpFlutterTranslateForTests();
  });

  setUp(() {
    settingsBloc = MockSettingsBloc();
    weatherBloc = MockWeatherBloc();

    final SettingsState settingsState = const SettingsInitial(
      language: Language.en,
      appVersion: '1.0.0 (1)',
    );
    final WeatherState weatherState = WeatherInitial(
      locale: 'en',
      dailyForecast: const DailyForecastDomain(
        forecast: <ForecastItemDomain>[],
      ),
      date: DateTime(2026),
    );

    when(() => settingsBloc.state).thenReturn(settingsState);
    when(() => weatherBloc.state).thenReturn(weatherState);
    whenListen(
      settingsBloc,
      Stream<SettingsState>.value(settingsState),
      initialState: settingsState,
    );
    whenListen(
      weatherBloc,
      Stream<WeatherState>.value(weatherState),
      initialState: weatherState,
    );
  });

  testWidgets(
    'ListView spans full screen width and accounts for AppBar height padding '
    'on wide screen',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<SettingsBloc>.value(value: settingsBloc),
            BlocProvider<WeatherBloc>.value(value: weatherBloc),
          ],
          child: prepareWidgetForTesting(
            SettingsPageDefaultLayout(
              rebuildSettingsWhen: (_, _) => false,
              onLanguageChanged: (_) {},
              rebuildUnitsWhen: (_, _) => false,
              onUnitsChanged: (_) {},
              onAboutTap: () {},
              onPrivacyTap: () {},
              onFeedbackTap: () {},
              onSupportTap: () {},
              onPinWidgetTap: () {},
              onUpdateFrequencyChanged: (_) {},
            ),
            localizationDelegate,
          ),
        ),
      );

      await tester.pumpAndSettle();

      final Finder listViewFinder = find.byType(ListView);
      expect(listViewFinder, findsOneWidget);

      final Size listViewSize = tester.getSize(listViewFinder);
      expect(listViewSize.width, equals(1200.0));

      final ListView listView = tester.widget<ListView>(listViewFinder);
      final EdgeInsets? padding = listView.padding as EdgeInsets?;
      expect(padding, isNotNull);
      expect(padding?.top, greaterThanOrEqualTo(kToolbarHeight + 16.0));

      final Finder innerContainerFinder = find.ancestor(
        of: find.byType(Column).first,
        matching: find.byType(Container),
      );
      final Container innerContainer = tester.widget<Container>(
        innerContainerFinder,
      );
      expect(innerContainer.constraints?.maxWidth, equals(600.0));
    },
  );
}
