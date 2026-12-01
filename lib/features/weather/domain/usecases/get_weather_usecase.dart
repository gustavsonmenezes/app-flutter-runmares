import 'package:runmares/features/weather/domain/weather_info.dart';
import 'package:runmares/features/weather/domain/weather_repository.dart';

class GetWeatherUseCase {
  const GetWeatherUseCase(this._repository);

  final IWeatherRepository _repository;

  Future<WeatherInfo?> call({
    required double latitude,
    required double longitude,
  }) {
    return _repository.getWeather(latitude: latitude, longitude: longitude);
  }
}
