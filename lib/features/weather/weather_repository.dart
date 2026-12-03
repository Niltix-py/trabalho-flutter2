import 'weather.dart';
import 'weather_service.dart';

abstract interface class WeatherRepository {
  Future<Weather> today();
}

class OpenMeteoWeatherRepository implements WeatherRepository {
  OpenMeteoWeatherRepository(this._service);
  final WeatherService _service;

  @override
  Future<Weather> today() => _service.today();
}
