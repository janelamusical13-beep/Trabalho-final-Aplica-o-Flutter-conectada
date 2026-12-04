import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/session_view_model.dart';
import 'caminhada_form_page.dart';
import 'caminhada_list_view_model.dart';

class CaminhadasListPage extends StatefulWidget {
  const CaminhadasListPage({super.key, required this.ownerId});

  final String ownerId;

  @override
  State<CaminhadasListPage> createState() => _CaminhadasListPageState();
}

class _CaminhadasListPageState extends State<CaminhadasListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CaminhadaListViewModel>().carregar(widget.ownerId);
      }
    });
  }

  Future<void> _abrirFormulario({dynamic caminhada}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CaminhadaFormPage(
          ownerId: widget.ownerId,
          caminhadaExistente: caminhada,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CaminhadaListViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diário de Caminhadas — Lavras'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            onPressed: () => vm.carregar(widget.ownerId),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sair',
            onPressed: () => context.read<SessionViewModel>().signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nova'),
      ),
      body: Column(
        children: [
          if (vm.avisoCache != null)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.secondaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(vm.avisoCache!),
            ),
          Expanded(child: _buildBody(context, vm)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, CaminhadaListViewModel vm) {
    switch (vm.estado) {
      case CaminhadaEstado.loading:
        return const Center(child: CircularProgressIndicator());
      case CaminhadaEstado.erro:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(vm.mensagemErro ?? 'Erro ao carregar caminhadas.'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => vm.carregar(widget.ownerId),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        );
      case CaminhadaEstado.vazio:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Nenhuma caminhada registrada ainda.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => _abrirFormulario(),
                child: const Text('Registrar primeira caminhada'),
              ),
            ],
          ),
        );
      case CaminhadaEstado.sucesso:
        return RefreshIndicator(
          onRefresh: () => vm.carregar(widget.ownerId),
          child: ListView.builder(
            itemCount: vm.itens.length,
            itemBuilder: (context, index) {
              final item = vm.itens[index];
              final tempTexto = item.temperaturaC != null
                  ? ' • ${item.temperaturaC!.toStringAsFixed(1)} °C em Lavras'
                  : '';
              final fotoTexto =
                  (item.fotoPath != null && item.fotoPath!.isNotEmpty)
                  ? ' • Com foto'
                  : ' • Sem foto';

              return ListTile(
                title: Text(item.titulo),
                subtitle: Text('${item.nota}$tempTexto$fotoTexto'),
                onTap: () => _abrirFormulario(caminhada: item),
                trailing: IconButton(
                  tooltip: 'Excluir',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => vm.remover(widget.ownerId, item.id),
                ),
              );
            },
          ),
        );
    }
  }
}
