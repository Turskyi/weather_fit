import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:feedback/feedback.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_translate/flutter_translate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nested/nested.dart';
import 'package:resend/resend.dart';
import 'package:weather_fit/app/settings_state_listener_content.dart';
import 'package:weather_fit/data/data_sources/local/local_data_source.dart';
import 'package:weather_fit/data/repositories/location_repository.dart';
import 'package:weather_fit/data/repositories/outfit_repository.dart';
import 'package:weather_fit/entities/models/weather/weather.dart';
import 'package:weather_fit/env/env.dart';
import 'package:weather_fit/extensions/build_context_extensions.dart';
import 'package:weather_fit/feedback/feedback_form.dart';
import 'package:weather_fit/res/constants/constants.dart' as constants;
import 'package:weather_fit/res/resources.dart';
import 'package:weather_fit/res/theme/cubit/theme_cubit.dart';
import 'package:weather_fit/router/app_route.dart';
import 'package:weather_fit/router/navigator.dart';
import 'package:weather_fit/search/bloc/search_bloc.dart';
import 'package:weather_fit/services/feedback_service.dart';
import 'package:weather_fit/services/home_widget_service.dart';
import 'package:weather_fit/services/update_service.dart';
import 'package:weather_fit/settings/bloc/settings_bloc.dart';
import 'package:weather_fit/weather/bloc/weather_bloc.dart';
import 'package:weather_repository/weather_repository.dart';

class WeatherFitApp extends StatelessWidget {
  const WeatherFitApp({
    required this.weatherRepository,
    required this.locationRepository,
    required this.outfitRepository,
    required this.homeWidgetService,
    required this.localDataSource,
    required this.feedbackService,
    required this.updateService,
    required this.routes,
    super.key,
  });

  final WeatherRepository weatherRepository;
  final LocationRepository locationRepository;
  final OutfitRepository outfitRepository;
  final HomeWidgetService homeWidgetService;
  final LocalDataSource localDataSource;
  final FeedbackService feedbackService;
  final UpdateService updateService;
  final Map<String, WidgetBuilder> routes;

  @override
  Widget build(BuildContext context) {
    Resend(apiKey: Env.resendApiKey);
    return MultiRepositoryProvider(
      providers: <SingleChildWidget>[
        RepositoryProvider<WeatherRepository>.value(value: weatherRepository),
        RepositoryProvider<LocationRepository>.value(value: locationRepository),
        RepositoryProvider<OutfitRepository>.value(value: outfitRepository),
        RepositoryProvider<LocalDataSource>.value(value: localDataSource),
        RepositoryProvider<HomeWidgetService>.value(value: homeWidgetService),
        RepositoryProvider<FeedbackService>.value(value: feedbackService),
        RepositoryProvider<UpdateService>.value(value: updateService),
      ],
      child: MultiBlocProvider(
        providers: <SingleChildWidget>[
          BlocProvider<ThemeCubit>(create: (BuildContext _) => ThemeCubit()),
          BlocProvider<WeatherBloc>(
            create: (BuildContext _) {
              return WeatherBloc(
                weatherRepository: weatherRepository,
                outfitRepository: outfitRepository,
                homeWidgetService: homeWidgetService,
                localDataSource: localDataSource,
              );
            },
          ),
          BlocProvider<SettingsBloc>(
            create: (BuildContext _) {
              return SettingsBloc(
                localDataSource,
                updateService,
                feedbackService,
              );
            },
          ),
          BlocProvider<SearchBloc>(
            create: (BuildContext _) {
              return SearchBloc(
                weatherRepository: weatherRepository,
                locationRepository: locationRepository,
                localDataSource: localDataSource,
              );
            },
          ),
        ],
        child: BlocBuilder<ThemeCubit, Color>(
          builder: (BuildContext context, Color color) {
            final Weather weather = context.watch<WeatherBloc>().state.weather;
            final SettingsState settingsState = context
                .watch<SettingsBloc>()
                .state;
            final bool completeDarkness =
                settingsState.debugForceNight || (weather.isDay == false);
            final LocalizationDelegate localizationDelegate = LocalizedApp.of(
              context,
            ).delegate;

            final bool isExtraSmall = context.isExtraSmallScreen;

            const String fontFamily = 'Montserrat';

            final ColorScheme lightColorScheme = ColorScheme.fromSeed(
              seedColor: color,
            );
            final ColorScheme darkColorScheme = ColorScheme.fromSeed(
              seedColor: color,
              brightness: Brightness.dark,
            );

            final Color scaffoldBackgroundColor = isExtraSmall
                ? Colors.black
                : lightColorScheme.primaryContainer;
            final Color darkScaffoldBackgroundColor = isExtraSmall
                ? Colors.black
                : darkColorScheme.primaryContainer;

            final ThemeData theme = ThemeData(
              useMaterial3: true,
              fontFamily: fontFamily,
              scaffoldBackgroundColor: scaffoldBackgroundColor,
              canvasColor: scaffoldBackgroundColor,
              appBarTheme: AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
                titleTextStyle: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: lightColorScheme.onSurface,
                ),
              ),
              colorScheme: isExtraSmall
                  ? lightColorScheme.copyWith(surface: Colors.black)
                  : lightColorScheme,
            );

            final ThemeData darkTheme = ThemeData(
              useMaterial3: true,
              fontFamily: fontFamily,
              scaffoldBackgroundColor: darkScaffoldBackgroundColor,
              canvasColor: darkScaffoldBackgroundColor,
              appBarTheme: AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
                titleTextStyle: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: darkColorScheme.onSurface,
                ),
              ),
              colorScheme: isExtraSmall
                  ? darkColorScheme.copyWith(surface: Colors.black)
                  : darkColorScheme,
              brightness: Brightness.dark,
            );

            return Resources(
              child: BetterFeedback(
                feedbackBuilder:
                    (
                      BuildContext _,
                      OnSubmit onSubmit,
                      ScrollController? scrollController,
                    ) {
                      return FeedbackForm(
                        onSubmit: onSubmit,
                        scrollController: scrollController,
                      );
                    },
                theme: FeedbackThemeData(
                  feedbackSheetColor: isExtraSmall
                      ? Colors.black
                      : (completeDarkness
                            ? darkColorScheme.surface
                            : lightColorScheme.surface),
                ),
                child: MaterialApp(
                  navigatorKey: navigatorKey,
                  debugShowCheckedModeBanner: false,
                  title: constants.kAppName,
                  localizationsDelegates: <LocalizationsDelegate<Object>>[
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                    localizationDelegate,
                  ],
                  supportedLocales: localizationDelegate.supportedLocales,
                  locale: localizationDelegate.currentLocale,
                  initialRoute: AppRoute.weather.path,
                  routes: routes,
                  builder: (BuildContext context, Widget? child) {
                    final ThemeData theme = Theme.of(context);
                    return ColoredBox(
                      color: theme.scaffoldBackgroundColor,
                      child: SettingsStateListenerContent(child: child),
                    );
                  },
                  theme: theme,
                  darkTheme: darkTheme,
                  themeMode: isExtraSmall
                      ? ThemeMode.dark
                      : (completeDarkness ? ThemeMode.dark : ThemeMode.light),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
