import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Mapa somente leitura para exibir o local da infração.
class MapaVisualizacao extends StatefulWidget {
  const MapaVisualizacao({
    super.key,
    required this.latitude,
    required this.longitude,
    this.altura = 220,
  });

  final double latitude;
  final double longitude;
  final double altura;

  @override
  State<MapaVisualizacao> createState() => _MapaVisualizacaoState();
}

class _MapaVisualizacaoState extends State<MapaVisualizacao> {
  final _controller = MapController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ponto = LatLng(widget.latitude, widget.longitude);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: widget.altura,
        child: FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: ponto,
            initialZoom: 16,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.detran.multa.mobile',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: ponto,
                  width: 40,
                  height: 40,
                  child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
