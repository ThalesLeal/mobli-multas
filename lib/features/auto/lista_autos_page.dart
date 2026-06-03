import 'package:flutter/material.dart';

import '../../core/http/api_client.dart';
import '../../core/theme/app_theme.dart';
import 'detalhe_auto_page.dart';

class ListaAutosPage extends StatefulWidget {
  const ListaAutosPage({super.key});

  @override
  State<ListaAutosPage> createState() => _ListaAutosPageState();
}

class _ListaAutosPageState extends State<ListaAutosPage> {
  final _api = ApiClient();
  List<dynamic> _items = [];
  String? _erro;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _loading = true;
      _erro = null;
    });
    try {
      final rows = await _api.listarAutos();
      setState(() => _items = rows);
    } catch (e) {
      setState(() => _erro = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _abrirDetalhe(Map<String, dynamic> row) {
    final id = row['id'];
    if (id is! int && id is! num) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetalheAutoPage(registroId: (id as num).toInt()),
      ),
    );
  }

  String _resumoLocal(Map<String, dynamic> row) {
    final vj = row['veiculo_json'];
    if (vj is Map) {
      final loc = vj['localizacao_infracao'];
      if (loc is Map) {
        final mun = loc['municipio'];
        final log = row['local'];
        if (mun != null && '$mun'.isNotEmpty) {
          return '$log • $mun';
        }
      }
    }
    return row['local']?.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Autos registrados'),
        actions: [
          IconButton(onPressed: _carregar, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _erro != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_erro!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
                  ),
                )
              : _items.isEmpty
                  ? const Center(child: Text('Nenhum registro ainda.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(12),
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final row = Map<String, dynamic>.from(_items[i] as Map);
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _abrirDetalhe(row),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                                    child: const Icon(Icons.description_outlined, color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${row['numero_ait']} — ${row['placa_veiculo']}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        if (_resumoLocal(row).isNotEmpty)
                                          Text(
                                            _resumoLocal(row),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                                          ),
                                        Text(
                                          '${row['data_registro']}'.replaceFirst('T', ' ').split('.').first,
                                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
