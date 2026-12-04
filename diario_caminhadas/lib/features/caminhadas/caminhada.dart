import 'package:cloud_firestore/cloud_firestore.dart';

class Caminhada {
  Caminhada({
    required this.id,
    required this.ownerId,
    required this.titulo,
    required this.nota,
    this.temperaturaC,
    this.fotoPath,
    this.criadoEm,
  });

  final String id;
  final String ownerId;
  final String titulo;
  final String nota;
  final double? temperaturaC;
  final String? fotoPath;
  final DateTime? criadoEm;

  Map<String, dynamic> toFirestore() {
    return {
      'ownerId': ownerId,
      'titulo': titulo,
      'nota': nota,
      'temperaturaC': temperaturaC,
      'fotoPath': fotoPath,
      'criadoEm': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toCacheMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'titulo': titulo,
      'nota': nota,
      'temperaturaC': temperaturaC,
      'fotoPath': fotoPath,
      'criadoEm': criadoEm?.toIso8601String(),
    };
  }

  factory Caminhada.fromMap(String id, Map<String, dynamic> map) {
    final rawDate = map['criadoEm'];
    DateTime? parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate);
    }
    return Caminhada(
      id: id,
      ownerId: (map['ownerId'] as String?) ?? '',
      titulo: (map['titulo'] as String?) ?? '',
      nota: (map['nota'] as String?) ?? '',
      temperaturaC: (map['temperaturaC'] as num?)?.toDouble(),
      fotoPath: map['fotoPath'] as String?,
      criadoEm: parsedDate,
    );
  }
}
