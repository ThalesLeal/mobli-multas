import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_theme.dart';

/// Mapa em tela cheia (fora do Form/scroll — evita loop de semantics).
class MapaConfirmacaoPage extends StatefulWidget {
  const MapaConfirmacaoPage({
    super.key,
    this.pontoInicial,
  });

  final LatLng? pontoInicial;

  @override
  State<MapaConfirmacaoPage> createState() => _MapaConfirmacaoPageState();
}

class _MapaConfirmacaoPageState extends State<MapaConfirmacaoPage> {
  static const _centroPb = LatLng(-7.1195, -34.8450);
  late final MapController _controller;
  LatLng? _marcador;

  @override
  void initState() {
    super.initState();
    _marcador = widget.pontoInicial;
    _controller = MapController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = _marcador ?? _centroPb;
      try {
        _controller.move(p, _marcador != null ? 16 : 12);
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirmar() {
    if (_marcador == null) return;
    Navigator.pop(context, _marcador);
  }

  @override
  Widget build(BuildContext context) {
    final centro = _marcador ?? _centroPb;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmar local'),
        actions: [
          TextButton(
            onPressed: _marcador == null ? null : _confirmar,
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: FlutterMap(
        mapController: _controller,
        options: MapOptions(
          initialCenter: centro,
          initialZoom: _marcador != null ? 16 : 12,
          onTap: (_, ponto) => setState(() => _marcador = ponto),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.detran.multa.mobile',
          ),
          if (_marcador != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: _marcador!,
                  width: 40,
                  height: 40,
                  child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                ),
              ],
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _marcador == null ? null : _confirmar,
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Usar este ponto'),
          ),
        ),
      ),
    );
  }
}
