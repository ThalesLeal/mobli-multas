import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/http/api_client.dart';
import '../../core/theme/app_theme.dart';
import 'widgets/mapa_confirmacao_page.dart';
import 'widgets/mapa_visualizacao.dart';

class DetalheAutoPage extends StatefulWidget {
  const DetalheAutoPage({super.key, required this.registroId});

  final int registroId;

  @override
  State<DetalheAutoPage> createState() => _DetalheAutoPageState();
}

class _DetalheAutoPageState extends State<DetalheAutoPage> {
  final _api = ApiClient();
  Map<String, dynamic>? _dados;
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
      final data = await _api.obterAutoDetalhe(widget.registroId);
      setState(() => _dados = data);
    } catch (e) {
      setState(() => _erro = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _str(dynamic v) {
    if (v == null) return '—';
    final s = '$v'.trim();
    return s.isEmpty ? '—' : s;
  }

  String _formatarData(dynamic v) {
    if (v == null) return '—';
    return '$v'.replaceFirst('T', ' ').split('.').first;
  }

  Widget _secao(String titulo, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              titulo,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _linha(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
          ),
          Expanded(child: Text(valor, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _dados;
    final end = d?['endereco'] is Map ? Map<String, dynamic>.from(d!['endereco'] as Map) : <String, dynamic>{};
    final lat = end['latitude'];
    final lng = end['longitude'];
    final temMapa = lat is num && lng is num;
    final latMapa = temMapa ? (lat as num).toDouble() : null;
    final lngMapa = temMapa ? (lng as num).toDouble() : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(d != null ? 'AIT ${_str(d['numero_ait'])}' : 'Detalhe do auto'),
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
              : d == null
                  ? const Center(child: Text('Registro não encontrado.'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (temMapa && latMapa != null && lngMapa != null) ...[
                            MapaVisualizacao(
                              latitude: latMapa,
                              longitude: lngMapa,
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MapaConfirmacaoPage(
                                      pontoInicial: LatLng(latMapa, lngMapa),
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.fullscreen),
                              label: const Text('Abrir mapa em tela cheia'),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (d['foto_url'] != null && '${d['foto_url']}'.trim().isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                '${d['foto_url']}',
                                height: 200,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  height: 120,
                                  color: Colors.grey.shade200,
                                  child: const Center(child: Text('Foto indisponível')),
                                ),
                              ),
                            ),
                          if (d['foto_url'] != null) const SizedBox(height: 12),
                          _secao('Autuação', [
                            _linha('Nº AIT', _str(d['numero_ait'])),
                            _linha('Placa', _str(d['placa_veiculo'])),
                            _linha('Situação', _str(d['situacao'])),
                            _linha('Tipo', _str(d['tipo_ait'])),
                            _linha('Data infração', _formatarData(d['data_infracao'])),
                            _linha('Registrado em', _formatarData(d['data_registro'])),
                            _linha('Agente', _str(d['agente_login'])),
                          ]),
                          _secao('Local da infração', [
                            _linha('Logradouro', _str(end['logradouro'])),
                            _linha('Número', _str(end['numero'])),
                            _linha('Bairro', _str(end['bairro'])),
                            _linha('Município', '${_str(end['municipio'])} / ${_str(end['uf'])}'),
                            _linha('CEP', _str(end['cep'])),
                            _linha('Posição', _str(end['posicao'])),
                            if (end['cruzamento'] != null)
                              _linha('Cruzamento', _str(end['cruzamento'])),
                            _linha('Local (completo)', _str(end['local_formatado'])),
                            if (latMapa != null && lngMapa != null)
                              _linha(
                                'Coordenadas',
                                '${latMapa.toStringAsFixed(5)}, ${lngMapa.toStringAsFixed(5)}',
                              ),
                          ]),
                          if (d['infracao'] is Map && (d['infracao'] as Map).isNotEmpty)
                            _secao('Infração', [
                              _linha(
                                'Código',
                                _str((d['infracao'] as Map)['label'] ?? (d['infracao'] as Map)['descricao']),
                              ),
                            ]),
                          if (d['veiculo'] is Map)
                            _secao('Veículo (DETRAN)', [
                              _linha('Marca/Modelo', _str((d['veiculo'] as Map)['marca_modelo'])),
                              _linha('Cor', _str((d['veiculo'] as Map)['cor'])),
                              _linha('Proprietário', _str((d['veiculo'] as Map)['proprietario'])),
                              _linha('Chassi', _str((d['veiculo'] as Map)['chassi'])),
                            ]),
                          if (d['condutor'] != null && '${d['condutor']}'.trim().isNotEmpty)
                            _secao('Condutor', [
                              _linha('Nome', _str(d['condutor'])),
                              _linha('CPF', _str(d['cpf_condutor'])),
                            ]),
                          if (d['observacao'] != null && '${d['observacao']}'.trim().isNotEmpty)
                            _secao('Observação', [
                              Text(_str(d['observacao'])),
                            ]),
                        ],
                      ),
                    ),
    );
  }
}
