import 'package:flutter/material.dart';

import '../../core/http/api_client.dart';
import '../../core/storage/app_config.dart';
import '../../core/storage/token_storage.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/detran_logo.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _userFocus = FocusNode();
  final _passFocus = FocusNode();
  final _api = ApiClient();
  bool _loading = false;
  bool _ocultarSenha = true;
  String? _erro;

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _erro = null;
    });
    try {
      final data = await _api.login(_userCtrl.text.trim(), _passCtrl.text);
      final user = data['user'] as Map<String, dynamic>? ?? {};
      await TokenStorage.saveSession(
        access: data['access'] as String,
        refresh: data['refresh'] as String,
        userLogin: user['login']?.toString() ?? _userCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } catch (e) {
      setState(() => _erro = _mensagemAmigavel(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _mensagemAmigavel(Object e) {
    final msg = e.toString();
    if (msg.contains('TimeoutException')) {
      return 'Servidor demorou para responder. Verifique o IP do Mac e tente novamente.';
    }
    if (msg.contains('SocketException') || msg.contains('Failed host lookup')) {
      if (AppConfig.isPhysicalDevice) {
        return 'Não foi possível conectar ao servidor. '
            'Use o app instalado com o IP do Mac na rede (DEV_API_HOST) '
            'e confira se o backend está em runserver 0.0.0.0:8000.';
      }
      return 'Não foi possível conectar ao servidor. Verifique sua internet ou fale com o suporte.';
    }
    if (msg.contains('DisallowedHost') || msg.contains('Invalid HTTP_HOST')) {
      return 'Servidor recusou o endereço. Reinicie o backend (runserver 0.0.0.0:8000).';
    }
    if (msg.contains('401') ||
        (msg.contains('Falha no login') && msg.contains('Credenciais'))) {
      return 'Login ou senha incorretos. Tente novamente.';
    }
    if (msg.contains('Falha no login')) {
      return 'Erro no servidor. Verifique se o backend está rodando no Mac.';
    }
    return 'Não foi possível entrar. Tente novamente em instantes.';
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _userFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _HeaderLogin(),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Bem-vindo',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Entre com seu usuário de agente para registrar autos e consultar placas.',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade700,
                                    height: 1.4,
                                  ),
                        ),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: _userCtrl,
                          focusNode: _userFocus,
                          textInputAction: TextInputAction.next,
                          keyboardType: TextInputType.text,
                          autocorrect: false,
                          enableSuggestions: false,
                          autofocus: true,
                          autofillHints: const [AutofillHints.username],
                          onTapOutside: (_) => FocusScope.of(context).unfocus(),
                          onFieldSubmitted: (_) => _passFocus.requestFocus(),
                          scrollPadding: const EdgeInsets.only(bottom: 120),
                          decoration: const InputDecoration(
                            labelText: 'Usuário',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Informe seu usuário'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passCtrl,
                          focusNode: _passFocus,
                          obscureText: _ocultarSenha,
                          textInputAction: TextInputAction.done,
                          keyboardType: TextInputType.visiblePassword,
                          autocorrect: false,
                          enableSuggestions: false,
                          autofillHints: const [AutofillHints.password],
                          onTapOutside: (_) => FocusScope.of(context).unfocus(),
                          onFieldSubmitted: (_) => _entrar(),
                          scrollPadding: const EdgeInsets.only(bottom: 120),
                          decoration: InputDecoration(
                            labelText: 'Senha',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _ocultarSenha
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                  () => _ocultarSenha = !_ocultarSenha),
                            ),
                          ),
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Informe sua senha'
                              : null,
                        ),
                        const SizedBox(height: 28),
                        FilledButton(
                          onPressed: _loading ? null : _entrar,
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Entrar'),
                        ),
                        if (_erro != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.error_outline,
                                    color: Colors.red.shade700, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _erro!,
                                    style: TextStyle(
                                        color: Colors.red.shade800,
                                        height: 1.35),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderLogin extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [
          const DetranLogo(size: 100),
          const SizedBox(height: 16),
          Text(
            'Multas — Agente',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'DETRAN · Registro de auto de infração',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
          ),
        ],
      ),
    );
  }
}
