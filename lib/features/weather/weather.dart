import '../../core/failure.dart';

class Weather {
  const Weather({required this.maxTemperature, required this.rainMm});

  final double maxTemperature;
  final double rainMm;

  /// Regra do produto: chuva de 5 mm ou mais dispensa regar plantas externas.
  bool get rainIsEnough => rainMm >= 5;

  factory Weather.fromJson(Object? json) {
    if (json case {
      'daily': {
        'temperature_2m_max': [final num max, ...],
        'precipitation_sum': [final num rain, ...],
      },
    }) {
      return Weather(maxTemperature: max.toDouble(), rainMm: rain.toDouble());
    }
    throw const Failure(
      FailureKind.invalidData,
      'A previsão veio em formato inesperado.',
    );
  }
}
