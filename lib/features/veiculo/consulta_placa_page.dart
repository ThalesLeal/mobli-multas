import 'package:flutter/material.dart';

import '../../core/http/api_client.dart';
import '../auto/registrar_auto_page.dart';

class ConsultaPlacaPage extends StatefulWidget {
  const ConsultaPlacaPage({super.key});

  @override
  State<ConsultaPlacaPage> createState() => _ConsultaPlacaPageState();
}

class _ConsultaPlacaPageState extends State<ConsultaPlacaPage> {
  final _placaCtrl = TextEditingController();
  final _api = ApiClient();
  Map<String, dynamic>? _data;
  String? _erro;
  bool _loading = false;

  Future<void> _consultar() async {
    setState(() {
      _erro = null;
      _data = null;
      _loading = true;
    });
    try {
      final res = await _api.consultarPlaca(_placaCtrl.text.trim().toUpperCase());
      setState(() => _data = res);
    } catch (e) {
      setState(() => _erro = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Widget> _linhasVeiculo(Map<String, dynamic>? veiculo) {
    if (veiculo == null || veiculo.isEmpty) {
      return [const Text('Veículo não encontrado no DETRAN.')];
    }
    return veiculo.entries
        .map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text('${e.key}: ${e.value}'),
            ))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final veiculo = _data?['veiculo'] as Map<String, dynamic>?;
    return Scaffold(
      appBar: AppBar(title: const Text('Consulta de placa')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _placaCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Placa',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _loading ? null : _consultar,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: const Text('Consultar DETRAN'),
            ),
            const SizedBox(height: 16),
            if (_erro != null) Text(_erro!, style: const TextStyle(color: Colors.red)),
            if (_data != null) ...[
              Expanded(
                child: Card(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Status: ${_data!['status_detran'] ?? '-'}'),
                        const SizedBox(height: 8),
                        const Text('Veículo', style: TextStyle(fontWeight: FontWeight.bold)),
                        ..._linhasVeiculo(veiculo),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RegistrarAutoPage(
                        placaInicial: _placaCtrl.text.trim(),
                        consultaDetran: _data,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_document),
                label: const Text('Registrar auto com esta placa'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
