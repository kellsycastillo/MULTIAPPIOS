// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tourism => 'Tourism';

  @override
  String get weather => 'Weather';

  @override
  String get nationalSpaceCenter => 'National Space Center';

  @override
  String get colombiaTourism => 'Tourism in Colombia 🇨🇴';

  @override
  String get bogotaWeather => 'Weather in Bogotá ☁️';

  @override
  String get issLocation => 'ISS Location';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get retry => 'Retry';

  @override
  String get loadingDataError => 'Error loading data.';

  @override
  String get addApiKey => 'Please, add your OpenWeatherMap API Key.';

  @override
  String get noWeatherData => 'No weather data available.';

  @override
  String get issLocationError => 'Could not get ISS location. Retrying...';

  @override
  String get gettingData => 'Getting data...';

  @override
  String get unknownLocation => 'Unknown location';

  @override
  String get unnamed => 'Unnamed';

  @override
  String get noDescription => 'No description.';

  @override
  String get appExplorer => 'App Explorer';

  @override
  String get language => 'Language';
}
