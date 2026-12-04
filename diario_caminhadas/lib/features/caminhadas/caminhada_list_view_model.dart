import 'package:flutter/foundation.dart';

import '../clima/clima_service.dart';
import 'caminhada.dart';
import 'caminhada_local_source.dart';
import 'caminhada_repository.dart';

enum CaminhadaEstado { loading, sucesso, vazio, erro }

class CaminhadaListViewModel extends ChangeNotifier {
  CaminhadaListViewModel({
    required CaminhadaRepository repository,
    required CaminhadaLocalSource localSource,
    required ClimaService climaService,
  }) : _repository = repository,
       _localSource = localSource,
       _climaService = climaService;

  final CaminhadaRepository _repository;
  final CaminhadaLocalSource _localSource;
  final ClimaService _climaService;

  CaminhadaEstado estado = CaminhadaEstado.loading;
  List<Caminhada> itens = [];
  String? mensagemErro;
  String? avisoCache;
  bool salvando = false;

  Future<void> carregar(String ownerId) async {
    estado = CaminhadaEstado.loading;
    mensagemErro = null;
    avisoCache = null;
    notifyListeners();

    try {
      final dados = await _repository.listarPorUsuario(ownerId);
      itens = dados;
      await _localSource.salvarCache(ownerId, dados);
      estado = itens.isEmpty ? CaminhadaEstado.vazio : CaminhadaEstado.sucesso;
    } catch (_) {
      final cached = await _localSource.lerCache(ownerId);
      if (cached != null && cached.itens.isNotEmpty) {
        itens = cached.itens;
        avisoCache = 'Dados salvos às ${cached.salvoAs}';
        estado = CaminhadaEstado.sucesso;
      } else {
        mensagemErro = 'Não foi possível carregar as caminhadas.';
        estado = CaminhadaEstado.erro;
      }
    } finally {
      notifyListeners();
    }
  }

  Future<void> adicionar({
    required String ownerId,
    required String titulo,
    required String nota,
    String? fotoPath,
  }) async {
    salvando = true;
    mensagemErro = null;
    notifyListeners();
    try {
      final temp = await _climaService.buscarTemperaturaAtualLavras();
      await _repository.criar(
        ownerId: ownerId,
        titulo: titulo,
        nota: nota,
        temperaturaC: temp,
        fotoPath: fotoPath,
      );
      await carregar(ownerId);
    } catch (_) {
      mensagemErro = 'Falha ao salvar caminhada.';
      notifyListeners();
    } finally {
      salvando = false;
      notifyListeners();
    }
  }

  Future<void> editar({
    required String ownerId,
    required String id,
    required String titulo,
    required String nota,
    String? fotoPath,
  }) async {
    salvando = true;
    mensagemErro = null;
    notifyListeners();
    try {
      await _repository.atualizar(
        id: id,
        titulo: titulo,
        nota: nota,
        fotoPath: fotoPath,
      );
      await carregar(ownerId);
    } catch (_) {
      mensagemErro = 'Falha ao atualizar caminhada.';
      notifyListeners();
    } finally {
      salvando = false;
      notifyListeners();
    }
  }

  Future<void> remover(String ownerId, String id) async {
    try {
      await _repository.excluir(id);
      await carregar(ownerId);
    } catch (_) {
      mensagemErro = 'Falha ao excluir caminhada.';
      notifyListeners();
    }
  }
}
