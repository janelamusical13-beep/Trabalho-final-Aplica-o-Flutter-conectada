import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../anexos/imagem_service.dart';
import 'caminhada.dart';
import 'caminhada_list_view_model.dart';

class CaminhadaFormPage extends StatefulWidget {
  const CaminhadaFormPage({
    super.key,
    required this.ownerId,
    this.caminhadaExistente,
  });

  final String ownerId;
  final Caminhada? caminhadaExistente;

  @override
  State<CaminhadaFormPage> createState() => _CaminhadaFormPageState();
}

class _CaminhadaFormPageState extends State<CaminhadaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _imagemService = ImagemService();

  late final TextEditingController _tituloCtrl;
  late final TextEditingController _notaCtrl;
  String? _fotoPath;
  String? _avisoFoto;

  bool get _editando => widget.caminhadaExistente != null;

  @override
  void initState() {
    super.initState();
    _tituloCtrl = TextEditingController(
      text: widget.caminhadaExistente?.titulo ?? '',
    );
    _notaCtrl = TextEditingController(
      text: widget.caminhadaExistente?.nota ?? '',
    );
    _fotoPath = widget.caminhadaExistente?.fotoPath;
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _notaCtrl.dispose();
    super.dispose();
  }

  Future<void> _selecionarFoto(ImageSource source) async {
    final res = await _imagemService.escolherFoto(source);
    if (!mounted) return;
    setState(() {
      if (res.path != null) {
        _fotoPath = res.path;
        _avisoFoto = null;
      } else {
        _avisoFoto = res.aviso;
      }
    });
  }

  Future<void> _persistir({required bool semFoto}) async {
    if (!_formKey.currentState!.validate()) return;
    final pathFinal = semFoto ? null : _fotoPath;
    final vm = context.read<CaminhadaListViewModel>();

    if (_editando) {
      await vm.editar(
        ownerId: widget.ownerId,
        id: widget.caminhadaExistente!.id,
        titulo: _tituloCtrl.text,
        nota: _notaCtrl.text,
        fotoPath: pathFinal,
      );
    } else {
      await vm.adicionar(
        ownerId: widget.ownerId,
        titulo: _tituloCtrl.text,
        nota: _notaCtrl.text,
        fotoPath: pathFinal,
      );
    }

    if (!mounted) return;
    if (vm.mensagemErro != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(vm.mensagemErro!)));
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final salvando = context.watch<CaminhadaListViewModel>().salvando;
    final temArquivoLocal =
        _fotoPath != null &&
        _fotoPath!.isNotEmpty &&
        File(_fotoPath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar caminhada' : 'Nova caminhada'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _tituloCtrl,
                decoration: const InputDecoration(
                  labelText: 'Título da caminhada',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Informe um título'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notaCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Nota / observações',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: salvando
                          ? null
                          : () => _selecionarFoto(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Câmera'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: salvando
                          ? null
                          : () => _selecionarFoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeria'),
                    ),
                  ),
                ],
              ),
              if (_avisoFoto != null) ...[
                const SizedBox(height: 8),
                Text(
                  _avisoFoto!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (_fotoPath != null && _fotoPath!.isNotEmpty) ...[
                const SizedBox(height: 12),
                if (temArquivoLocal)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(_fotoPath!),
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  Text('Foto selecionada: $_fotoPath'),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: salvando ? null : () => _persistir(semFoto: false),
                child: salvando
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _editando ? 'Salvar alterações' : 'Salvar caminhada',
                      ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: salvando ? null : () => _persistir(semFoto: true),
                child: const Text('Salvar sem foto'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
