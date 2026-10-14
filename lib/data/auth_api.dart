import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

String _defaultApiBaseUrl(TargetPlatform platform) {
  const configuredUrl = String.fromEnvironment('API_BASE_URL');
  if (configuredUrl.isNotEmpty) return configuredUrl;
  if (platform == TargetPlatform.android) {
    return 'http://10.0.2.2:5000';
  }
  return 'http://127.0.0.1:5000';
}

enum TipoUsuario { cliente, funcionario }

class UsuarioAutenticado {
  const UsuarioAutenticado({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipo,
  });

  final int id;
  final String nome;
  final String email;
  final TipoUsuario tipo;
}

class AuthApiException implements Exception {
  const AuthApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthApi {
  AuthApi({
    http.Client? client,
    String? baseUrl,
    TargetPlatform? targetPlatform,
  }) : _client = client ?? http.Client(),
       _baseUrl =
           (baseUrl ??
                   _defaultApiBaseUrl(targetPlatform ?? defaultTargetPlatform))
               .replaceFirst(RegExp(r'/+$'), '');

  final http.Client _client;
  final String _baseUrl;

  Future<UsuarioAutenticado> login({
    required String email,
    required String senha,
  }) async {
    final resposta = await _post('/auth/login', {
      'email': email,
      'senha': senha,
    });
    final usuario = resposta['usuario'];
    final tipo = resposta['tipo_usuario'];
    if (usuario is! Map<String, dynamic> ||
        usuario['id'] is! int ||
        usuario['nome'] is! String ||
        usuario['email'] is! String ||
        (tipo != 'cliente' && tipo != 'funcionario')) {
      throw const AuthApiException(
        'A API retornou uma resposta de login inválida.',
      );
    }

    return UsuarioAutenticado(
      id: usuario['id'] as int,
      nome: usuario['nome'] as String,
      email: usuario['email'] as String,
      tipo: tipo == 'cliente' ? TipoUsuario.cliente : TipoUsuario.funcionario,
    );
  }

  Future<int> cadastrarCliente(Map<String, Object?> dados) async {
    final resposta = await _post('/auth/cadastro', dados);
    final id = resposta['id_cliente'];
    if (id is! int) {
      throw const AuthApiException(
        'A API cadastrou a conta, mas retornou uma resposta inválida.',
      );
    }
    return id;
  }

  Future<void> enviarFotosCliente({
    required int idCliente,
    required Uint8List frenteCnh,
    required Uint8List versoCnh,
    required Uint8List rosto,
  }) async {
    final requisicao =
        http.MultipartRequest(
            'POST',
            Uri.parse('$_baseUrl/auth/fotos/$idCliente'),
          )
          ..files.add(
            http.MultipartFile.fromBytes(
              'foto_frente_cnh',
              frenteCnh,
              filename: 'frente_cnh.jpg',
            ),
          )
          ..files.add(
            http.MultipartFile.fromBytes(
              'foto_verso_cnh',
              versoCnh,
              filename: 'verso_cnh.jpg',
            ),
          )
          ..files.add(
            http.MultipartFile.fromBytes(
              'foto_rosto',
              rosto,
              filename: 'rosto.jpg',
            ),
          );

    late final http.StreamedResponse resposta;
    try {
      resposta = await _client
          .send(requisicao)
          .timeout(const Duration(seconds: 30));
    } on http.ClientException {
      throw const AuthApiException(
        'Nao foi possivel conectar a API Flask para enviar as fotos. Confira se o servidor esta ativo e acessivel pelo dispositivo.',
      );
    } on TimeoutException {
      throw const AuthApiException('O envio das fotos excedeu o tempo limite.');
    }

    final respostaCompleta = await http.Response.fromStream(resposta);
    _validarResposta(respostaCompleta);
  }

  Future<Map<String, dynamic>> _post(
    String caminho,
    Map<String, Object?> dados,
  ) async {
    late final http.Response resposta;
    try {
      resposta = await _client
          .post(
            Uri.parse('$_baseUrl$caminho'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(dados),
          )
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw AuthApiException(
        'Não foi possível conectar a $_baseUrl$caminho. '
        'Confirme se o Flask está ativo e se API_BASE_URL aponta para ele. '
        'No Windows local use http://127.0.0.1:5000; no emulador Android, '
        'http://10.0.2.2:5000.',
      );
    } on TimeoutException {
      throw AuthApiException(
        'Sem resposta de $_baseUrl$caminho após 15 segundos. '
        'Confirme se o Flask está ativo e '
        'se API_BASE_URL aponta para o computador que está executando o Flask.',
      );
    }

    return _validarResposta(resposta);
  }

  Map<String, dynamic> _validarResposta(http.Response resposta) {
    final Object? corpo;
    try {
      corpo = jsonDecode(resposta.body);
    } on FormatException {
      throw const AuthApiException('A API retornou uma resposta inválida.');
    }

    if (corpo is! Map<String, dynamic>) {
      throw const AuthApiException('A API retornou uma resposta inválida.');
    }
    if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
      final erro = corpo['error'];
      throw AuthApiException(
        erro is String ? erro : 'A API recusou a solicitacao.',
      );
    }
    return corpo;
  }
}

final AuthApi authApi = AuthApi();
