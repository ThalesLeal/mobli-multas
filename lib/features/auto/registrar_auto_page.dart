import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/http/api_client.dart';

class RegistrarAutoPage extends StatefulWidget {
  const RegistrarAutoPage({super.key});

  @override
  State<RegistrarAutoPage> createState() => _RegistrarAutoPageState();
}

class _RegistrarAutoPageState extends State<RegistrarAutoPage> {
  final _numeroCtrl = TextEditingController();
  final _placaCtrl = TextEditingController();
  final _localCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  final _api = ApiClient();
  XFile? _foto;
  String? _status;
  bool _loading = false;

  Future<void> _tirarFoto() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 75);
    if (img != null) setState(() => _foto = img);
  }

  Future<void> _escolherGaleria() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (img != null) setState(() => _foto = img);
  }

  Future<void> _registrar() async {
    if (_numeroCtrl.text.trim().isEmpty || _placaCtrl.text.trim().isEmpty) {
      setState(() => _status = 'Informe número do AIT e placa.');
      return;
    }
    setState(() {
      _status = null;
      _loading = true;
    });
    try {
      final res = await _api.registrarAuto(
        numeroAit: _numeroCtrl.text.trim(),
        placa: _placaCtrl.text.trim().toUpperCase(),
        local: _localCtrl.text.trim(),
        observacao: _obsCtrl.text.trim(),
        foto: _foto,
      );
      setState(
        () => _status = 'Auto registrado: ${res['numero_ait']} (AIT id=${res['ait_id']})',
      );
    } catch (e) {
      setState(() => _status = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar auto')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _numeroCtrl,
            decoration: const InputDecoration(
              labelText: 'Número do AIT',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _placaCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              labelText: 'Placa',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _localCtrl,
            decoration: const InputDecoration(
              labelText: 'Local da infração',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _obsCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Observação',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          if (_foto != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(File(_foto!.path), height: 180, fit: BoxFit.cover),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _tirarFoto,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Tirar foto'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _escolherGaleria,
            icon: const Icon(Icons.photo_library),
            label: const Text('Escolher da galeria'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _loading ? null : _registrar,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
            label: Text(_loading ? 'Enviando...' : 'Enviar auto'),
          ),
          if (_status != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(_status!),
            ),
        ],
      ),
    );
  }
}
