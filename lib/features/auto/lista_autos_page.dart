import 'package:flutter/material.dart';

import '../../core/http/api_client.dart';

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
      setState(() => _erro = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
              ? Center(child: Text(_erro!, style: const TextStyle(color: Colors.red)))
              : _items.isEmpty
                  ? const Center(child: Text('Nenhum registro ainda.'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, i) {
                        final row = _items[i] as Map<String, dynamic>;
                        return ListTile(
                          title: Text('${row['numero_ait']} — ${row['placa_veiculo']}'),
                          subtitle: Text('${row['agente_login']} • ${row['data_registro']}'),
                        );
                      },
                    ),
    );
  }
}
