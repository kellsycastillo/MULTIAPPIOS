// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get tourism => 'Turismo';

  @override
  String get weather => 'Clima';

  @override
  String get nationalSpaceCenter => 'National Space Center';

  @override
  String get colombiaTourism => 'Turismo en Colombia 🇨🇴';

  @override
  String get bogotaWeather => 'Clima en Bogotá ☁️';

  @override
  String get issLocation => 'Ubicación de la EEI';

  @override
  String get latitude => 'Latitud';

  @override
  String get longitude => 'Longitud';

  @override
  String get retry => 'Reintentar';

  @override
  String get loadingDataError => 'Error al cargar los datos.';

  @override
  String get addApiKey => 'Por favor, añade tu API Key de OpenWeatherMap.';

  @override
  String get noWeatherData => 'No hay datos de clima disponibles.';

  @override
  String get issLocationError =>
      'No se pudo obtener la ubicación de la EEI. Verificando de nuevo...';

  @override
  String get gettingData => 'Obteniendo datos...';

  @override
  String get unknownLocation => 'Ubicación desconocida';

  @override
  String get unnamed => 'Sin nombre';

  @override
  String get noDescription => 'Sin descripción.';

  @override
  String get appExplorer => 'App Explorer';

  @override
  String get language => 'Idioma';
}
