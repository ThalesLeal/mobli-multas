import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/app_config.dart';

class ApiClient {
  Future<String?> _token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access');
  }

  Map<String, String> _authHeaders(String? token) => {
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> login(String user, String pass) async {
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/auth/jwt/login/');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'login': user, 'password': pass}),
    );
    if (response.statusCode >= 400) {
      throw Exception('Falha no login: ${response.body}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> consultarPlaca(String placa) async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/mobile/veiculos/placa/$placa/');
    final response = await http.get(uri, headers: _authHeaders(token));
    if (response.statusCode >= 400) {
      throw Exception('Erro na consulta: ${response.body}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> listarAutos() async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/mobile/autos/');
    final response = await http.get(uri, headers: _authHeaders(token));
    if (response.statusCode >= 400) {
      throw Exception('Erro ao listar: ${response.body}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['results'] as List<dynamic>? ?? []);
  }

  Future<Map<String, dynamic>> registrarAuto({
    required String numeroAit,
    required String placa,
    String? local,
    String? observacao,
    XFile? foto,
  }) async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/mobile/autos/registrar/');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(_authHeaders(token))
      ..fields['numero_ait'] = numeroAit
      ..fields['placa_veiculo'] = placa;
    if (local != null && local.isNotEmpty) request.fields['local'] = local;
    if (observacao != null && observacao.isNotEmpty) {
      request.fields['observacao'] = observacao;
    }
    if (foto != null) {
      request.files.add(await http.MultipartFile.fromPath('foto', foto.path));
    }
    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode >= 400) {
      throw Exception('Erro ao registrar: $body');
    }
    return jsonDecode(body) as Map<String, dynamic>;
  }
}
