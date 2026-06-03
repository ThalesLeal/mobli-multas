import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:async';

import '../../core/http/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_dropdown_field.dart';
import 'widgets/localizacao_mapa_section.dart';

class RegistrarAutoPage extends StatefulWidget {
  const RegistrarAutoPage({
    super.key,
    this.placaInicial,
    this.consultaDetran,
  });

  final String? placaInicial;
  final Map<String, dynamic>? consultaDetran;

  @override
  State<RegistrarAutoPage> createState() => _RegistrarAutoPageState();
}

class _RegistrarAutoPageState extends State<RegistrarAutoPage> {
  static const _tiposAitPadrao = [
    {'valor': 'TALAO_ELETRONICO', 'label': 'Talão eletrônico'},
    {'valor': 'TALAO_IMPRESSO', 'label': 'Talão impresso'},
    {'valor': 'ELETRONICO', 'label': 'Eletrônico'},
  ];

  static const _ufsPadrao = ['PB', 'PE', 'RN', 'CE', 'AL', 'SE', 'BA'];

  static const _posicoesPadrao = [
    {'valor': 'CRUZAMENTO', 'label': 'Cruzamento'},
    {'valor': 'DIREITA', 'label': 'Direita'},
    {'valor': 'ESQUERDA', 'label': 'Esquerda'},
    {'valor': 'CENTRO', 'label': 'Centro'},
  ];

  final _formKey = GlobalKey<FormState>();
  final _api = ApiClient();

  final _serieCtrl = TextEditingController(text: 'A021');
  final _numeroCtrl = TextEditingController();
  final _placaCtrl = TextEditingController();
  final _chassiCtrl = TextEditingController();
  final _numeroInfracaoCtrl = TextEditingController();
  final _descInfracaoCtrl = TextEditingController();
  final _cepCtrl = TextEditingController();
  final _localCtrl = TextEditingController();
  final _numeroLocalCtrl = TextEditingController();
  final _cruzamentoCtrl = TextEditingController();
  final _condutorNomeCtrl = TextEditingController();
  final _condutorCpfCtrl = TextEditingController();
  final _condutorCnhCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  DateTime _dataInfracao = DateTime.now();
  String _tipoAit = 'TALAO_ELETRONICO';
  String? _posicaoLocal;
  int? _infracaoId;
  int? _agenteId;
  String? _condutorUf;
  bool _condutorIdentificado = false;
  double? _latitude;
  double? _longitude;
  bool _localConfirmado = false;
  String? _municipioInfracao;
  String? _ufInfracao;
  String? _bairroInfracao;

  List<Map<String, dynamic>> _tiposAit = [];
  List<Map<String, dynamic>> _posicoes = [];
  List<Map<String, dynamic>> _infracoes = [];
  List<Map<String, dynamic>> _agentes = [];
  List<String> _ufsCondutor = [];

  Map<String, dynamic>? _consultaDetran;
  String _statusDetran = '';
  XFile? _foto;
  String? _status;
  String? _erroCatalogo;
  bool _loadingCatalogo = true;
  bool _loadingDetran = false;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    if (widget.placaInicial?.isNotEmpty == true) {
      _placaCtrl.text = widget.placaInicial!.toUpperCase();
    }
    _consultaDetran = widget.consultaDetran;
    _aplicarVeiculoDetran();
    _carregarCatalogo();
  }

  Map<String, dynamic>? get _veiculo {
    final v = _consultaDetran?['veiculo'];
    if (v is Map<String, dynamic>) return v;
    if (v is Map) return Map<String, dynamic>.from(v);
    return null;
  }

  String _str(dynamic v) => v == null ? '' : '$v'.trim();

  List<Map<String, dynamic>> get _tiposDisponiveis =>
      _tiposAit.isNotEmpty ? _tiposAit : _tiposAitPadrao;

  List<Map<String, dynamic>> get _posicoesDisponiveis =>
      _posicoes.isNotEmpty ? _posicoes : _posicoesPadrao;

  String? get _tipoAitValido {
    final valores = _tiposDisponiveis.map((t) => t['valor']?.toString()).whereType<String>();
    if (valores.contains(_tipoAit)) return _tipoAit;
    return valores.isNotEmpty ? valores.first : null;
  }

  int? get _infracaoIdValido {
    if (_infracaoId == null) return null;
    final ids = _infracoes.map((e) => (e['id'] as num).toInt());
    return ids.contains(_infracaoId) ? _infracaoId : null;
  }

  List<String> get _ufsDisponiveis =>
      _ufsCondutor.isNotEmpty ? _ufsCondutor : _ufsPadrao;

  String? get _condutorUfValida =>
      _condutorUf != null && _ufsDisponiveis.contains(_condutorUf) ? _condutorUf : null;

  int? _idAgente(dynamic row) {
    final id = row['id'];
    if (id is int) return id;
    if (id is num) return id.toInt();
    return int.tryParse('$id');
  }

  void _aplicarVeiculoDetran() {
    final v = _veiculo;
    if (v == null) return;
    _chassiCtrl.text = _str(v['chassi']);
    _statusDetran = _str(_consultaDetran?['status_detran']);
  }

  Future<void> _carregarCatalogo() async {
    setState(() {
      _loadingCatalogo = true;
      _erroCatalogo = null;
    });
    try {
      final cat = await _api
          .catalogoRegistroAuto()
          .timeout(const Duration(seconds: 20));
      _serieCtrl.text = cat['serie_ait_padrao']?.toString() ?? 'A021';
      _tiposAit = (cat['tipos_ait'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _posicoes = (cat['posicoes_local'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _infracoes = (cat['infracoes'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _agentes = (cat['agentes'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      _ufsCondutor = (cat['ufs_condutor'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();
      if (_tiposDisponiveis.isNotEmpty &&
          !_tiposDisponiveis.any((t) => t['valor']?.toString() == _tipoAit)) {
        _tipoAit = _tiposDisponiveis.first['valor']?.toString() ?? 'TALAO_ELETRONICO';
      }
    } on TimeoutException {
      _erroCatalogo =
          'Servidor não respondeu a tempo. Verifique o backend e o IP em DEV_API_HOST.';
    } catch (e) {
      _erroCatalogo =
          'Catálogo indisponível. Usando listas padrão — confira login e backend ($e).';
      _tiposAit = [];
      _posicoes = [];
    } finally {
      if (mounted) setState(() => _loadingCatalogo = false);
    }
  }

  Future<void> _consultarPlaca() async {
    final placa = _placaCtrl.text.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    if (placa.length < 7) {
      setState(() => _status = 'Informe uma placa válida.');
      return;
    }
    setState(() {
      _loadingDetran = true;
      _status = null;
    });
    try {
      final res = await _api.consultarPlaca(placa);
      setState(() {
        _consultaDetran = res;
        _placaCtrl.text = _str(_veiculo?['placa']).isNotEmpty ? _str(_veiculo?['placa']) : placa;
        _aplicarVeiculoDetran();
        _status = 'Consulta DETRAN concluída.';
      });
    } catch (e) {
      setState(() => _status = 'DETRAN: $e');
    } finally {
      if (mounted) setState(() => _loadingDetran = false);
    }
  }

  Future<void> _buscarInfracao() async {
    final termo = _descInfracaoCtrl.text.trim();
    if (termo.length < 4) return;
    try {
      final lista = await _api.buscarInfracoesPorDescricao(termo);
      if (lista.isEmpty) return;
      final primeira = Map<String, dynamic>.from(lista.first as Map);
      setState(() {
        _infracaoId = primeira['id'] as int?;
        _numeroInfracaoCtrl.text = '${primeira['id']}';
        if (termo.length < 12) {
          _descInfracaoCtrl.text = primeira['descricao']?.toString() ?? termo;
        }
        _status = 'Infração vinculada: ${primeira['id']}';
      });
    } catch (_) {}
  }

  Future<void> _escolherDataHora() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _dataInfracao,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );
    if (data == null || !mounted) return;
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dataInfracao),
    );
    if (hora == null) return;
    setState(() {
      _dataInfracao = DateTime(data.year, data.month, data.day, hora.hour, hora.minute);
    });
  }

  Future<void> _escolherFoto() async {
    final origem = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tirar foto (câmera)'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da galeria'),
              subtitle: const Text('Equivalente a "Anexar arquivo" no sistema web'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (origem == null || !mounted) return;

    setState(() => _status = null);
    try {
      final img = await ImagePicker().pickImage(
        source: origem,
        imageQuality: 75,
        maxWidth: 2048,
      );
      if (img != null && mounted) {
        setState(() {
          _foto = img;
          _status = 'Foto anexada com sucesso.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _status = origem == ImageSource.camera
            ? 'Câmera indisponível. Reinstale o app após atualizar (permissão NSCameraUsageDescription) ou use a galeria.'
            : 'Não foi possível abrir a galeria: $e';
      });
    }
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_foto == null) {
      setState(() => _status = 'A fotografia da infração é obrigatória.');
      return;
    }
    if (_infracaoId == null) {
      setState(() => _status = 'Selecione ou busque a infração.');
      return;
    }
    if (_posicaoLocal == null) {
      setState(() => _status = 'Selecione a posição do local.');
      return;
    }
    if (_condutorIdentificado &&
        (_condutorUf == null || _condutorUf!.isEmpty)) {
      setState(() => _status = 'Selecione a UF da CNH do condutor.');
      return;
    }
    if (!_localConfirmado || _latitude == null || _longitude == null) {
      setState(() => _status = 'Busque o CEP, ajuste o pino no mapa e confirme o local.');
      return;
    }

    setState(() {
      _status = null;
      _enviando = true;
    });
    try {
      final res = await _api.registrarAuto(
        serieAit: _serieCtrl.text.trim().toUpperCase(),
        numeroAitSeq: _numeroCtrl.text.trim(),
        placa: _placaCtrl.text.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase(),
        dataInfracao: _dataInfracao,
        tipoAit: _tipoAit,
        infracaoId: _infracaoId!,
        posicaoLocal: _posicaoLocal!,
        local: _localCtrl.text.trim(),
        cepReferencia: _cepCtrl.text.replaceAll(RegExp(r'\D'), ''),
        latitude: _latitude!,
        longitude: _longitude!,
        municipioInfracao: _municipioInfracao,
        ufInfracao: _ufInfracao,
        bairroInfracao: _bairroInfracao,
        foto: _foto!,
        agenteTransitoId: _agenteId,
        chassiVeiculo: _chassiCtrl.text.trim(),
        numeroLocal: _numeroLocalCtrl.text.trim(),
        localCruzamento: _cruzamentoCtrl.text.trim(),
        condutorIdentificado: _condutorIdentificado,
        condutor: _condutorIdentificado ? _condutorNomeCtrl.text.trim() : null,
        cpfCondutor: _condutorIdentificado ? _condutorCpfCtrl.text.trim() : null,
        cnhCondutor: _condutorIdentificado ? _condutorCnhCtrl.text.trim() : null,
        condutorUf: _condutorIdentificado ? _condutorUf : null,
        observacao: _obsCtrl.text.trim(),
      );
      if (!mounted) return;
      final detran = res['detran'];
      final detranStatus = detran is Map ? detran['status_detran'] : null;
      final renainf = res['numero_renainf'] ?? (detran is Map ? detran['numero_renainf'] : null);
      final msgRenainf = renainf != null ? ' RENAINF: $renainf.' : '';
      final msgDetran = detranStatus == 'OK'
          ? ' Enviado ao DETRAN (G97).$msgRenainf'
          : detranStatus != null
              ? ' Gravado localmente; DETRAN: $detranStatus.'
              : '';
      setState(() {
        _status = 'AIT registrado: ${res['numero_ait']} (id=${res['ait_id']}).$msgDetran';
      });
    } catch (e) {
      setState(() => _status = e.toString());
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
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

  Widget _campoSomenteLeitura(String label, String valor) {
    final texto = valor.isEmpty ? '-' : valor;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.grey.shade100,
        ),
        child: Text(texto, style: const TextStyle(fontSize: 16)),
      ),
    );
  }

  void _atualizarLocalizacao({
    required double? latitude,
    required double? longitude,
    required bool confirmado,
    String? municipio,
    String? uf,
    String? bairro,
  }) {
    if (_latitude == latitude &&
        _longitude == longitude &&
        _localConfirmado == confirmado &&
        _municipioInfracao == municipio &&
        _ufInfracao == uf &&
        _bairroInfracao == bairro) {
      return;
    }
    setState(() {
      _latitude = latitude;
      _longitude = longitude;
      _localConfirmado = confirmado;
      _municipioInfracao = municipio;
      _ufInfracao = uf;
      _bairroInfracao = bairro;
    });
  }

  @override
  Widget build(BuildContext context) {
    final v = _veiculo;
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar auto')),
      body: _loadingCatalogo
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  if (_erroCatalogo != null)
                    Text(_erroCatalogo!, style: const TextStyle(color: Colors.red)),
                  Text(
                    'Formulário alinhado ao sistema administrativo.',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 12),
                  _secao('Identificação da autuação', [
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _serieCtrl,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              labelText: 'Série *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Informe a série' : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _numeroCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(
                              labelText: 'Número *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Informe o número' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _escolherDataHora,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Data e hora *',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          '${_dataInfracao.day.toString().padLeft(2, '0')}/'
                          '${_dataInfracao.month.toString().padLeft(2, '0')}/'
                          '${_dataInfracao.year} '
                          '${_dataInfracao.hour.toString().padLeft(2, '0')}:'
                          '${_dataInfracao.minute.toString().padLeft(2, '0')}',
                        ),
                      ),
                    ),
                    AppDropdownField<String>(
                      label: 'Tipo *',
                      selected: _tipoAitValido,
                      options: _tiposDisponiveis
                          .map((t) {
                            final valor = t['valor']?.toString();
                            if (valor == null || valor.isEmpty) return null;
                            return AppSelectOption<String>(
                              value: valor,
                              label: t['label']?.toString() ?? valor,
                            );
                          })
                          .whereType<AppSelectOption<String>>()
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _tipoAit = v);
                      },
                    ),
                    const SizedBox(height: 8),
                    AppDropdownField<int>(
                      label: 'Agente de trânsito',
                      selected: _agenteId,
                      options: [
                        const AppSelectOption<int>(value: null, label: 'Selecione...'),
                        ..._agentes.map((row) {
                          final id = _idAgente(row);
                          if (id == null) return null;
                          return AppSelectOption<int>(
                            value: id,
                            label: row['label']?.toString() ?? row['nome']?.toString() ?? '',
                          );
                        }).whereType<AppSelectOption<int>>(),
                      ],
                      onChanged: (v) => setState(() => _agenteId = v),
                    ),
                  ]),
                  _secao('Veículo', [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _placaCtrl,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              labelText: 'Placa *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                              final p = (v ?? '').replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
                              return p.length < 7 ? 'Placa inválida' : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: _loadingDetran ? null : _consultarPlaca,
                          tooltip: 'Consultar DETRAN',
                          icon: _loadingDetran
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.search),
                        ),
                      ],
                    ),
                    if (_statusDetran.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('Status DETRAN: $_statusDetran',
                            style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                      ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _chassiCtrl,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Chassi',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (v != null) ...[
                      const SizedBox(height: 8),
                      _campoSomenteLeitura('UF', _str(v['uf'])),
                      _campoSomenteLeitura('Proprietário', _str(v['proprietario'])),
                      _campoSomenteLeitura(
                        'Marca/Modelo',
                        _str(v['marca_modelo'] ?? v['marcaModelo']),
                      ),
                      _campoSomenteLeitura('Cor', _str(v['cor'])),
                      _campoSomenteLeitura('Espécie', _str(v['especie_veiculo'])),
                      _campoSomenteLeitura('Tipo', _str(v['tipo_veiculo'])),
                    ],
                  ]),
                  _secao('Infração', [
                    TextFormField(
                      controller: _numeroInfracaoCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Número (ID da infração) *',
                        hintText: 'ID retornado na busca',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: () async {
                            final id = int.tryParse(_numeroInfracaoCtrl.text.trim());
                            if (id != null) {
                              setState(() => _infracaoId = id);
                            }
                          },
                        ),
                      ),
                      onChanged: (v) {
                        final id = int.tryParse(v.trim());
                        if (id != null && id != _infracaoId) {
                          setState(() => _infracaoId = id);
                        }
                      },
                      validator: (v) {
                        if (_infracoes.isNotEmpty) return null;
                        final id = int.tryParse((v ?? '').trim());
                        return id == null ? 'Informe o ID da infração' : null;
                      },
                    ),
                    const SizedBox(height: 8),
                    if (_infracoes.isEmpty)
                      Text(
                        'Lista de infrações vazia. Informe o ID e a descrição e use a busca.',
                        style: TextStyle(color: Colors.orange.shade800, fontSize: 13),
                      )
                    else
                      AppDropdownField<int>(
                        label: 'Infração (código) *',
                        selected: _infracaoIdValido,
                        options: _infracoes
                            .map((row) {
                              final id = (row['id'] as num).toInt();
                              return AppSelectOption<int>(
                                value: id,
                                label: row['label']?.toString() ?? '$id',
                              );
                            })
                            .toList(),
                        onChanged: (v) {
                          setState(() {
                            _infracaoId = v;
                            if (v != null) _numeroInfracaoCtrl.text = '$v';
                            final row = _infracoes.firstWhere(
                              (e) => (e['id'] as num).toInt() == v,
                              orElse: () => {},
                            );
                            if (row.isNotEmpty) {
                              _descInfracaoCtrl.text = row['descricao']?.toString() ?? '';
                            }
                          });
                        },
                      ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _descInfracaoCtrl,
                      decoration: InputDecoration(
                        labelText: 'Descrição *',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.search),
                          onPressed: _buscarInfracao,
                        ),
                      ),
                      onFieldSubmitted: (_) => _buscarInfracao(),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Informe a descrição' : null,
                    ),
                  ]),
                  _secao('Endereço', [
                    AppDropdownField<String>(
                      label: 'Posição *',
                      selected: _posicoesDisponiveis.any((p) => p['valor'] == _posicaoLocal)
                          ? _posicaoLocal
                          : null,
                      options: _posicoesDisponiveis
                          .map((p) {
                            final valor = p['valor']?.toString();
                            if (valor == null) return null;
                            return AppSelectOption<String>(
                              value: valor,
                              label: p['label']?.toString() ?? valor,
                            );
                          })
                          .whereType<AppSelectOption<String>>()
                          .toList(),
                      onChanged: (v) => setState(() => _posicaoLocal = v),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _localCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Local *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Informe o local' : null,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _numeroLocalCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Número',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    LocalizacaoMapaSection(
                      cepController: _cepCtrl,
                      localController: _localCtrl,
                      numeroLocalController: _numeroLocalCtrl,
                      latitude: _latitude,
                      longitude: _longitude,
                      localConfirmado: _localConfirmado,
                      onLocalizacaoAlterada: _atualizarLocalizacao,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _cruzamentoCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Em cruzamento a',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ]),
                  _secao('Condutor', [
                    const Text('Condutor identificado?'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: FilterChip(
                            label: const Text('Não'),
                            selected: !_condutorIdentificado,
                            onSelected: (_) => setState(() => _condutorIdentificado = false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilterChip(
                            label: const Text('Sim'),
                            selected: _condutorIdentificado,
                            onSelected: (_) => setState(() => _condutorIdentificado = true),
                          ),
                        ),
                      ],
                    ),
                    if (_condutorIdentificado) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _condutorNomeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nome *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => _condutorIdentificado && (v == null || v.trim().isEmpty)
                            ? 'Obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _condutorCpfCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'CPF',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _condutorCnhCtrl,
                        decoration: const InputDecoration(
                          labelText: 'CNH *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => _condutorIdentificado && (v == null || v.trim().isEmpty)
                            ? 'Obrigatório'
                            : null,
                      ),
                      const SizedBox(height: 8),
                      AppDropdownField<String>(
                        label: 'UF CNH *',
                        selected: _condutorUfValida,
                        options: _ufsDisponiveis
                            .map((uf) => AppSelectOption<String>(value: uf, label: uf))
                            .toList(),
                        onChanged: (v) => setState(() => _condutorUf = v),
                      ),
                    ],
                  ]),
                  _secao('Informações complementares', [
                    TextFormField(
                      controller: _obsCtrl,
                      maxLength: 30,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Observação',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_foto != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(File(_foto!.path), height: 160, fit: BoxFit.cover),
                      ),
                    const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _escolherFoto,
                    icon: const Icon(Icons.attach_file),
                    label: Text(_foto == null ? 'AIT digitalizado / foto *' : 'Trocar arquivo'),
                  ),
                  ]),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _enviando ? null : _registrar,
                    icon: _enviando
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.save),
                    label: Text(_enviando ? 'Salvando…' : 'Salvar AIT'),
                  ),
                  if (_status != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(_status!),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  void dispose() {
    _serieCtrl.dispose();
    _numeroCtrl.dispose();
    _placaCtrl.dispose();
    _chassiCtrl.dispose();
    _numeroInfracaoCtrl.dispose();
    _descInfracaoCtrl.dispose();
    _cepCtrl.dispose();
    _localCtrl.dispose();
    _numeroLocalCtrl.dispose();
    _cruzamentoCtrl.dispose();
    _condutorNomeCtrl.dispose();
    _condutorCpfCtrl.dispose();
    _condutorCnhCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }
}
