import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../storage/app_config.dart';

class ApiClient {
  static const _timeout = Duration(seconds: 30);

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
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'login': user, 'password': pass}),
        )
        .timeout(_timeout);
    if (response.statusCode >= 400) {
      throw Exception('Falha no login: ${response.body}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> consultarPlaca(String placa) async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/mobile/veiculos/placa/$placa/');
    final resolved =
        await http.get(uri, headers: _authHeaders(token)).timeout(_timeout);
    if (resolved.statusCode >= 400) {
      throw Exception('Erro na consulta: ${resolved.body}');
    }
    return jsonDecode(resolved.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> catalogoRegistroAuto() async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/mobile/autos/catalogo-registro/');
    final resolved =
        await http.get(uri, headers: _authHeaders(token)).timeout(_timeout);
    if (resolved.statusCode >= 400) {
      throw Exception('Erro ao carregar catálogo: ${resolved.body}');
    }
    return jsonDecode(resolved.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> obterAutoDetalhe(int id) async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/mobile/autos/$id/');
    final resolved =
        await http.get(uri, headers: _authHeaders(token)).timeout(_timeout);
    if (resolved.statusCode >= 400) {
      throw Exception(_extrairErroApi(resolved.body));
    }
    return jsonDecode(resolved.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> listarAutos() async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/mobile/autos/');
    final resolved =
        await http.get(uri, headers: _authHeaders(token)).timeout(_timeout);
    if (resolved.statusCode >= 400) {
      throw Exception('Erro ao listar: ${resolved.body}');
    }
    final data = jsonDecode(resolved.body) as Map<String, dynamic>;
    return (data['results'] as List<dynamic>? ?? []);
  }

  Future<Map<String, dynamic>> consultarCep(String cep, {String numero = ''}) async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/mobile/cep/$cep/').replace(
      queryParameters: numero.isNotEmpty ? {'numero': numero} : null,
    );
    final resolved =
        await http.get(uri, headers: _authHeaders(token)).timeout(_timeout);
    if (resolved.statusCode >= 400) {
      throw Exception(_extrairErroApi(resolved.body));
    }
    return jsonDecode(resolved.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> geocodificarEndereco({
    required String logradouro,
    String numero = '',
    String bairro = '',
    String municipio = '',
    String uf = '',
  }) async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/mobile/geocode/').replace(
      queryParameters: {
        'logradouro': logradouro,
        if (numero.isNotEmpty) 'numero': numero,
        if (bairro.isNotEmpty) 'bairro': bairro,
        if (municipio.isNotEmpty) 'municipio': municipio,
        if (uf.isNotEmpty) 'uf': uf,
      },
    );
    final resolved =
        await http.get(uri, headers: _authHeaders(token)).timeout(_timeout);
    if (resolved.statusCode >= 400) {
      throw Exception(_extrairErroApi(resolved.body));
    }
    return jsonDecode(resolved.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> buscarInfracoesPorDescricao(String descricao) async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/infracoes/por-descricao/').replace(
      queryParameters: {'descricao': descricao},
    );
    final resolved =
        await http.get(uri, headers: _authHeaders(token)).timeout(_timeout);
    if (resolved.statusCode >= 400) {
      throw Exception('Erro ao buscar infração: ${resolved.body}');
    }
    final data = jsonDecode(resolved.body);
    if (data is List) return data;
    if (data is Map && data['results'] is List) return data['results'] as List;
    return [];
  }

  Future<Map<String, dynamic>> registrarAuto({
    required String serieAit,
    required String numeroAitSeq,
    required String placa,
    required DateTime dataInfracao,
    required String tipoAit,
    required int infracaoId,
    required String posicaoLocal,
    required String local,
    required String cepReferencia,
    required double latitude,
    required double longitude,
    required XFile foto,
    String? municipioInfracao,
    String? ufInfracao,
    String? bairroInfracao,
    int? agenteTransitoId,
    String? chassiVeiculo,
    String? numeroLocal,
    String? localCruzamento,
    bool condutorIdentificado = false,
    String? condutor,
    String? cpfCondutor,
    String? cnhCondutor,
    String? condutorUf,
    String? observacao,
  }) async {
    final token = await _token();
    final base = await AppConfig.baseUrl();
    final uri = Uri.parse('$base/api/mobile/autos/registrar/');
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(_authHeaders(token))
      ..fields['serie_ait'] = serieAit
      ..fields['numero_ait_seq'] = numeroAitSeq
      ..fields['placa_veiculo'] = placa
      ..fields['data_infracao'] = dataInfracao.toUtc().toIso8601String()
      ..fields['tipo_ait'] = tipoAit
      ..fields['infracao_id'] = '$infracaoId'
      ..fields['posicao_local'] = posicaoLocal
      ..fields['local'] = local
      ..fields['cep_referencia'] = cepReferencia
      ..fields['latitude'] = '$latitude'
      ..fields['longitude'] = '$longitude'
      ..fields['condutor_identificado'] = condutorIdentificado ? 'true' : 'false';

    if (municipioInfracao != null && municipioInfracao.isNotEmpty) {
      request.fields['municipio_infracao'] = municipioInfracao;
    }
    if (ufInfracao != null && ufInfracao.isNotEmpty) {
      request.fields['uf_infracao'] = ufInfracao;
    }
    if (bairroInfracao != null && bairroInfracao.isNotEmpty) {
      request.fields['bairro_infracao'] = bairroInfracao;
    }

    if (agenteTransitoId != null) {
      request.fields['agente_transito_id'] = '$agenteTransitoId';
    }
    if (chassiVeiculo != null && chassiVeiculo.isNotEmpty) {
      request.fields['chassi_veiculo'] = chassiVeiculo;
    }
    if (numeroLocal != null && numeroLocal.isNotEmpty) {
      request.fields['numero_local'] = numeroLocal;
    }
    if (localCruzamento != null && localCruzamento.isNotEmpty) {
      request.fields['local_cruzamento'] = localCruzamento;
    }
    if (condutor != null && condutor.isNotEmpty) request.fields['condutor'] = condutor;
    if (cpfCondutor != null && cpfCondutor.isNotEmpty) {
      request.fields['cpf_condutor'] = cpfCondutor;
    }
    if (cnhCondutor != null && cnhCondutor.isNotEmpty) {
      request.fields['cnh_condutor'] = cnhCondutor;
    }
    if (condutorUf != null && condutorUf.isNotEmpty) {
      request.fields['condutor_uf'] = condutorUf;
    }
    if (observacao != null && observacao.isNotEmpty) {
      request.fields['observacao'] = observacao;
    }
    request.files.add(await http.MultipartFile.fromPath('foto', foto.path));

    final streamed = await request.send().timeout(_timeout);
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode >= 400) {
      final msg = _extrairErroApi(body);
      throw Exception(msg);
    }
    return jsonDecode(body) as Map<String, dynamic>;
  }

  String _extrairErroApi(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      if (data['detail'] != null) return '${data['detail']}';
    } catch (_) {}
    return 'Erro ao registrar: $body';
  }
}
