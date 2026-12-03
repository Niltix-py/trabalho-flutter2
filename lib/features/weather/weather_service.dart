import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/failure.dart';
import 'weather.dart';

/// Previsão do dia em Lavras (MG) pela API pública Open-Meteo, sem chave.
/// A coordenada é fixa: a localização da pessoa não é coletada.
class WeatherService {
  WeatherService(this._client, {this.timeout = const Duration(seconds: 8)});

  final http.Client _client;
  final Duration timeout;

  static final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': '-21.245',
    'longitude': '-45.000',
    'daily': 'temperature_2m_max,precipitation_sum',
    'timezone': 'America/Sao_Paulo',
    'forecast_days': '1',
  });

  Future<Weather> today() async {
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw const Failure(FailureKind.server, 'Previsão indisponível agora.');
      }
      return Weather.fromJson(jsonDecode(response.body));
    } on TimeoutException {
      throw const Failure(
        FailureKind.timeout,
        'A previsão demorou para responder.',
      );
    } on FormatException {
      throw const Failure(
        FailureKind.invalidData,
        'A previsão veio em formato inesperado.',
      );
    } on Failure {
      rethrow;
    } on Exception {
      throw const Failure(
        FailureKind.network,
        'Sem conexão para consultar a previsão.',
      );
    }
  }
}
