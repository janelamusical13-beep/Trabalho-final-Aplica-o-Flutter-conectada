import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ClimaService {
  ClimaService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const double _latLavras = -21.2453;
  static const double _lonLavras = -44.9997;

  Future<double?> buscarTemperaturaAtualLavras() async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$_latLavras&longitude=$_lonLavras&current=temperature_2m',
    );
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final current = data['current'] as Map<String, dynamic>?;
      final temp = current?['temperature_2m'];
      return temp is num ? temp.toDouble() : null;
    } on TimeoutException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
