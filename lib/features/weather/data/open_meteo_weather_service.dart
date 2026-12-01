import 'package:http/http.dart' as http;
import 'package:runmares/features/weather/domain/weather_info.dart';
import 'package:runmares/features/weather/domain/weather_repository.dart';
import 'package:runmares/features/weather/external/datasources/open_meteo_weather_datasource.dart';

class OpenMeteoWeatherService implements IWeatherRepository {
  OpenMeteoWeatherService([http.Client? client])
      : _datasource = OpenMeteoWeatherDatasource(client);

  final OpenMeteoWeatherDatasource _datasource;

  @override
  Future<WeatherInfo?> getWeather({
    required double latitude,
    required double longitude,
  }) {
    return _datasource.getWeather(latitude: latitude, longitude: longitude);
  }
}
