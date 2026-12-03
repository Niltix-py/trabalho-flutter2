import 'dart:async';

import 'package:diario_plantas/core/failure.dart';
import 'package:diario_plantas/features/weather/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

WeatherService service(Future<http.Response> Function(http.Request) handler) =>
    WeatherService(
      MockClient(handler),
      timeout: const Duration(milliseconds: 20),
    );

Matcher failsWith(FailureKind kind) =>
    throwsA(isA<Failure>().having((f) => f.kind, 'kind', kind));

void main() {
  test('converte a resposta e aplica a regra de chuva', () async {
    final weather = await service(
      (_) async => http.Response(
        '{"daily":{"temperature_2m_max":[29.4],"precipitation_sum":[5]}}',
        200,
      ),
    ).today();
    expect(weather.maxTemperature, 29.4);
    expect(weather.rainIsEnough, isTrue);
  });

  test('HTTP 503 vira falha de servidor', () {
    expect(
      service((_) async => http.Response('', 503)).today(),
      failsWith(FailureKind.server),
    );
  });

  test('resposta que não chega vira timeout', () {
    expect(
      service((_) => Completer<http.Response>().future).today(),
      failsWith(FailureKind.timeout),
    );
  });

  test('JSON incompleto ou inválido vira falha de dados', () async {
    for (final body in ['{"daily":{}}', '<html>']) {
      await expectLater(
        service((_) async => http.Response(body, 200)).today(),
        failsWith(FailureKind.invalidData),
      );
    }
  });
}
