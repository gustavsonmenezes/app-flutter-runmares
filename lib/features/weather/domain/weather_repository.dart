import 'package:runmares/features/weather/domain/weather_info.dart';

abstract interface class IWeatherRepository {
  Future<WeatherInfo?> getWeather({
    required double latitude,
    required double longitude,
  });
}
