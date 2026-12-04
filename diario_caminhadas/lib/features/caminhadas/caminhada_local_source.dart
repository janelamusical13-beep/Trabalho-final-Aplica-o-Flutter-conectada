import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'caminhada.dart';

class CacheSnapshot {
  CacheSnapshot({required this.itens, required this.salvoAs});

  final List<Caminhada> itens;
  final String salvoAs;
}

class CaminhadaLocalSource {
  static const _prefixItens = 'cache_caminhadas_';
  static const _prefixHora = 'cache_hora_';

  Future<void> salvarCache(String userId, List<Caminhada> itens) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');

    final encoded = jsonEncode(itens.map((e) => e.toCacheMap()).toList());
    await prefs.setString('$_prefixItens$userId', encoded);
    await prefs.setString('$_prefixHora$userId', '$hh:$mm');
  }

  Future<CacheSnapshot?> lerCache(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString('$_prefixItens$userId');
    final hora = prefs.getString('$_prefixHora$userId');
    if (rawJson == null || hora == null) return null;

    final decoded = jsonDecode(rawJson) as List<dynamic>;
    final itens = decoded.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      return Caminhada.fromMap((map['id'] as String?) ?? '', map);
    }).toList();

    return CacheSnapshot(itens: itens, salvoAs: hora);
  }
}
