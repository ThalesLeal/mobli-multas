import 'package:flutter/material.dart';

import '../../core/storage/token_storage.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/menu_card.dart';
import '../auto/lista_autos_page.dart';
import '../auto/registrar_auto_page.dart';
import '../veiculo/consulta_placa_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _agenteLogin;

  @override
  void initState() {
    super.initState();
    _carregarAgente();
  }

  Future<void> _carregarAgente() async {
    final login = await TokenStorage.login();
    if (mounted) setState(() => _agenteLogin = login);
  }

  Future<void> _sair() async {
    await TokenStorage.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel do agente'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: _sair,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
          if (_agenteLogin != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                      child: const Icon(Icons.badge_outlined, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Olá, $_agenteLogin',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          Text(
                            'Escolha uma ação abaixo',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          MenuCard(
            icon: Icons.search,
            title: 'Consultar placa',
            subtitle: 'Dados do veículo no DETRAN',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ConsultaPlacaPage()),
            ),
          ),
          const SizedBox(height: 12),
          MenuCard(
            icon: Icons.camera_alt_outlined,
            title: 'Registrar auto',
            subtitle: 'AIT com foto, DETRAN, CEP e mapa',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RegistrarAutoPage()),
            ),
          ),
          const SizedBox(height: 12),
          MenuCard(
            icon: Icons.list_alt_outlined,
            title: 'Meus registros',
            subtitle: 'Autos enviados por você',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ListaAutosPage()),
            ),
          ),
          ],
        ),
      ),
    );
  }
}
