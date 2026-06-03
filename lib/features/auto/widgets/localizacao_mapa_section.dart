import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/http/api_client.dart';
import '../../../core/theme/app_theme.dart';
import 'mapa_confirmacao_page.dart';

/// CEP + confirmação de local em tela de mapa separada.
class LocalizacaoMapaSection extends StatefulWidget {
  const LocalizacaoMapaSection({
    super.key,
    required this.cepController,
    required this.localController,
    required this.numeroLocalController,
    required this.onLocalizacaoAlterada,
    this.latitude,
    this.longitude,
    this.localConfirmado = false,
  });

  final TextEditingController cepController;
  final TextEditingController localController;
  final TextEditingController numeroLocalController;
  final void Function({
    required double? latitude,
    required double? longitude,
    required bool confirmado,
    String? municipio,
    String? uf,
    String? bairro,
  }) onLocalizacaoAlterada;

  final double? latitude;
  final double? longitude;
  final bool localConfirmado;

  @override
  State<LocalizacaoMapaSection> createState() => _LocalizacaoMapaSectionState();
}

class _LocalizacaoMapaSectionState extends State<LocalizacaoMapaSection> {
  final _api = ApiClient();
  static const _centroPb = LatLng(-7.1195, -34.8450);

  LatLng? _marcador;
  bool _buscandoCep = false;
  bool _buscandoGps = false;
  bool _confirmado = false;
  String? _status;
  String? _municipio;
  String? _uf;
  String? _bairro;

  @override
  void initState() {
    super.initState();
    _confirmado = widget.localConfirmado;
    if (widget.latitude != null && widget.longitude != null) {
      _marcador = LatLng(widget.latitude!, widget.longitude!);
    }
  }

  void _notificar() {
    widget.onLocalizacaoAlterada(
      latitude: _marcador?.latitude,
      longitude: _marcador?.longitude,
      confirmado: _confirmado,
      municipio: _municipio,
      uf: _uf,
      bairro: _bairro,
    );
  }

  Future<void> _abrirMapa() async {
    final ponto = await Navigator.push<LatLng>(
      context,
      MaterialPageRoute(
        builder: (_) => MapaConfirmacaoPage(pontoInicial: _marcador),
      ),
    );
    if (ponto == null) return;
    setState(() {
      _marcador = ponto;
      _confirmado = false;
      _status = 'Pino definido. Marque a confirmação abaixo.';
    });
    _notificar();
  }

  Future<void> _buscarCep() async {
    final cep = widget.cepController.text.replaceAll(RegExp(r'\D'), '');
    if (cep.length != 8) {
      setState(() => _status = 'Informe um CEP com 8 dígitos.');
      return;
    }
    setState(() {
      _buscandoCep = true;
      _status = 'Consultando CEP...';
      _confirmado = false;
    });
    try {
      final data = await _api.consultarCep(
        cep,
        numero: widget.numeroLocalController.text.trim(),
      );
      final logradouro = '${data['logradouro'] ?? ''}'.trim();
      if (logradouro.isNotEmpty) {
        widget.localController.text = logradouro;
      }
      _municipio = '${data['municipio'] ?? ''}'.trim();
      _uf = '${data['uf'] ?? ''}'.trim();
      _bairro = '${data['bairro'] ?? ''}'.trim();

      final lat = data['latitude'];
      final lng = data['longitude'];
      if (lat != null && lng != null) {
        _marcador = LatLng((lat as num).toDouble(), (lng as num).toDouble());
        setState(() => _status = 'CEP localizado. Abra o mapa para ajustar o pino.');
      } else {
        _marcador ??= _centroPb;
        setState(() {
          _status = data['geocode_aviso']?.toString() ??
              'CEP encontrado. Abra o mapa e marque o local.';
        });
      }
    } catch (e) {
      setState(() => _status = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _buscandoCep = false);
    }
    _notificar();
  }

  Future<void> _usarMinhaLocalizacao() async {
    setState(() {
      _buscandoGps = true;
      _status = 'Obtendo GPS...';
      _confirmado = false;
    });
    try {
      var permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }
      if (permissao == LocationPermission.denied ||
          permissao == LocationPermission.deniedForever) {
        setState(() => _status = 'Permissão de localização negada.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      _marcador = LatLng(pos.latitude, pos.longitude);
      setState(() => _status = 'GPS obtido. Abra o mapa para confirmar o pino.');
    } catch (e) {
      setState(() => _status = 'GPS: $e');
    } finally {
      if (mounted) setState(() => _buscandoGps = false);
    }
    _notificar();
  }

  Future<void> _atualizarMapaPeloEndereco() async {
    final logradouro = widget.localController.text.trim();
    if (logradouro.length < 3) {
      setState(() => _status = 'Preencha o logradouro ou busque o CEP.');
      return;
    }
    setState(() => _status = 'Atualizando coordenadas...');
    try {
      final geo = await _api.geocodificarEndereco(
        logradouro: logradouro,
        numero: widget.numeroLocalController.text.trim(),
        bairro: _bairro ?? '',
        municipio: _municipio ?? '',
        uf: _uf ?? '',
      );
      _marcador = LatLng(
        (geo['latitude'] as num).toDouble(),
        (geo['longitude'] as num).toDouble(),
      );
      setState(() => _status = 'Coordenadas atualizadas. Abra o mapa para confirmar.');
    } catch (e) {
      setState(() => _status = e.toString().replaceFirst('Exception: ', ''));
    }
    _notificar();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: widget.cepController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8),
          ],
          decoration: const InputDecoration(
            labelText: 'CEP *',
            hintText: '00000000',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _buscandoCep ? null : _buscarCep,
            child: _buscandoCep
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Buscar CEP'),
          ),
        ),
        if (_municipio != null && _municipio!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '$_municipio / $_uf${_bairro != null && _bairro!.isNotEmpty ? ' — $_bairro' : ''}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
          ),
        if (_marcador != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Pino: ${_marcador!.latitude.toStringAsFixed(5)}, ${_marcador!.longitude.toStringAsFixed(5)}',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _buscandoGps ? null : _usarMinhaLocalizacao,
                icon: const Icon(Icons.my_location, size: 18),
                label: const Text('Minha posição'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _atualizarMapaPeloEndereco,
                icon: const Icon(Icons.map, size: 18),
                label: const Text('Geocodificar'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _abrirMapa,
          icon: const Icon(Icons.map_outlined),
          label: Text(
            _marcador == null ? 'Abrir mapa e marcar local *' : 'Ajustar pino no mapa',
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: _confirmado,
              activeColor: AppColors.primary,
              onChanged: _marcador == null
                  ? null
                  : (v) {
                      setState(() {
                        _confirmado = v ?? false;
                        if (_confirmado) {
                          _status = 'Local confirmado.';
                        }
                      });
                      _notificar();
                    },
            ),
            Expanded(
              child: GestureDetector(
                onTap: _marcador == null
                    ? null
                    : () {
                        setState(() {
                          _confirmado = !_confirmado;
                          if (_confirmado) _status = 'Local confirmado.';
                        });
                        _notificar();
                      },
                child: const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text('Confirmo que o pino está no local da infração *'),
                ),
              ),
            ),
          ],
        ),
        if (_status != null)
          Text(
            _status!,
            style: TextStyle(
              fontSize: 13,
              color: _confirmado ? Colors.green.shade700 : Colors.grey.shade700,
            ),
          ),
      ],
    );
  }
}
