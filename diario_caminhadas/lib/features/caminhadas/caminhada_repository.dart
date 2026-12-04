import 'package:cloud_firestore/cloud_firestore.dart';

import 'caminhada.dart';

class CaminhadaRepository {
  CaminhadaRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<Caminhada>> listarPorUsuario(String ownerId) async {
    final snap = await _firestore
        .collection('caminhadas')
        .where('ownerId', isEqualTo: ownerId)
        .get();
    final lista = snap.docs
        .map((doc) => Caminhada.fromMap(doc.id, doc.data()))
        .toList();
    lista.sort((a, b) {
      final da = a.criadoEm ?? DateTime.fromMillisecondsSinceEpoch(0);
      final db = b.criadoEm ?? DateTime.fromMillisecondsSinceEpoch(0);
      return db.compareTo(da);
    });
    return lista;
  }

  Future<void> criar({
    required String ownerId,
    required String titulo,
    required String nota,
    double? temperaturaC,
    String? fotoPath,
  }) async {
    await _firestore.collection('caminhadas').add({
      'ownerId': ownerId,
      'titulo': titulo.trim(),
      'nota': nota.trim(),
      'temperaturaC': temperaturaC,
      'fotoPath': fotoPath,
      'criadoEm': FieldValue.serverTimestamp(),
    });
  }

  Future<void> atualizar({
    required String id,
    required String titulo,
    required String nota,
    String? fotoPath,
  }) async {
    await _firestore.collection('caminhadas').doc(id).update({
      'titulo': titulo.trim(),
      'nota': nota.trim(),
      'fotoPath': fotoPath,
    });
  }

  Future<void> excluir(String id) async {
    await _firestore.collection('caminhadas').doc(id).delete();
  }
}
