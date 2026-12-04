import 'dart:convert';

import 'package:diario_caminhadas/features/clima/clima_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

class _MockHttpClient extends Mock implements http.Client {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uri.parse('https://api.open-meteo.com'));
  });

  test('retorna temperatura atual em Lavras quando HTTP 200', () async {
    final client = _MockHttpClient();
    when(() => client.get(any())).thenAnswer(
      (_) async => http.Response(
        jsonEncode({
          'current': {'temperature_2m': 24.5},
        }),
        200,
      ),
    );

    final service = ClimaService(client: client);
    final temp = await service.buscarTemperaturaAtualLavras();

    expect(temp, 24.5);
  });

  test('retorna null quando API responde erro HTTP', () async {
    final client = _MockHttpClient();
    when(() => client.get(any()))
        .thenAnswer((_) async => http.Response('erro', 500));

    final service = ClimaService(client: client);
    final temp = await service.buscarTemperaturaAtualLavras();

    expect(temp, isNull);
  });
}
