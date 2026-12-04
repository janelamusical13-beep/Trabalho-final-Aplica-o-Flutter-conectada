import 'package:diario_caminhadas/features/caminhadas/caminhada.dart';
import 'package:diario_caminhadas/features/caminhadas/caminhada_list_view_model.dart';
import 'package:diario_caminhadas/features/caminhadas/caminhada_local_source.dart';
import 'package:diario_caminhadas/features/caminhadas/caminhada_repository.dart';
import 'package:diario_caminhadas/features/clima/clima_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockClimaService extends Mock implements ClimaService {}

class _ThrowingRepository extends CaminhadaRepository {
  _ThrowingRepository() : super(firestore: FakeFirebaseFirestore());

  @override
  Future<List<Caminhada>> listarPorUsuario(String ownerId) async {
    throw Exception('sem rede');
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('transita para vazio e depois sucesso ao adicionar caminhada', () async {
    final fakeDb = FakeFirebaseFirestore();
    final repo = CaminhadaRepository(firestore: fakeDb);
    final local = CaminhadaLocalSource();
    final clima = _MockClimaService();
    when(() => clima.buscarTemperaturaAtualLavras())
        .thenAnswer((_) async => 22.0);

    final vm = CaminhadaListViewModel(
      repository: repo,
      localSource: local,
      climaService: clima,
    );

    await vm.carregar('user_1');
    expect(vm.estado, CaminhadaEstado.vazio);

    await vm.adicionar(
      ownerId: 'user_1',
      titulo: 'Trilha da Serrinha',
      nota: 'Manhã tranquila',
    );

    expect(vm.estado, CaminhadaEstado.sucesso);
    expect(vm.itens.length, 1);
    expect(vm.itens.first.titulo, 'Trilha da Serrinha');
    expect(vm.itens.first.temperaturaC, 22.0);
  });

  test(
    'usa cache local com aviso "Dados salvos às" quando repositório falha',
    () async {
      SharedPreferences.setMockInitialValues({
        'cache_caminhadas_user_1': '[{"id":"1","ownerId":"user_1","titulo":"Parque","nota":"Cache","temperaturaC":21.0,"fotoPath":null,"criadoEm":null}]',
        'cache_hora_user_1': '08:15',
      });

      final vm = CaminhadaListViewModel(
        repository: _ThrowingRepository(),
        localSource: CaminhadaLocalSource(),
        climaService: _MockClimaService(),
      );

      await vm.carregar('user_1');
      expect(vm.estado, CaminhadaEstado.sucesso);
      expect(vm.avisoCache, 'Dados salvos às 08:15');
      expect(vm.itens.first.titulo, 'Parque');
    },
  );
}
