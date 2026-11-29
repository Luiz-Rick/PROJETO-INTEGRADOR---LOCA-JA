import 'dart:async';
import 'dart:convert';
import 'auth_session_store.dart' as sessao;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

enum TipoUsuario { cliente, funcionario }

enum PerfilFuncionario { funcionario, administrador }

class UsuarioAutenticado {
  const UsuarioAutenticado({
    required this.id,
    required this.nome,
    required this.email,
    required this.tipo,
    this.perfilFuncionario,
    this.nivelAcessoAdmin,
  });

  final int id;
  final String nome;
  final String email;
  final TipoUsuario tipo;
  final PerfilFuncionario? perfilFuncionario;
  final String? nivelAcessoAdmin;
}

class PerfilAutenticado {
  const PerfilAutenticado({
    required this.id,
    required this.nome,
    required this.cpf,
    required this.cnh,
    required this.cnhCategoria,
    required this.cnhValidade,
    required this.telefone,
    required this.cidade,
    required this.email,
    required this.endereco,
  });

  final int id;
  final String nome;
  final String cpf;
  final String cnh;
  final String cnhCategoria;
  final String cnhValidade;
  final String telefone;
  final String cidade;
  final String email;
  final Map<String, String> endereco;

  factory PerfilAutenticado.fromJson(Map<String, dynamic> json) =>
      PerfilAutenticado(
        id: json['id'] as int,
        nome: json['nome'] as String? ?? '',
        cpf: json['cpf'] as String? ?? '',
        cnh: json['cnh'] as String? ?? '',
        cnhCategoria: json['cnh_categoria'] as String? ?? '',
        cnhValidade: '${json['cnh_validade'] ?? ''}',
        telefone: json['telefone'] as String? ?? '',
        cidade: json['cidade'] as String? ?? '',
        email: json['email'] as String? ?? '',
        endereco: (json['endereco'] as Map<String, dynamic>? ?? {}).map(
          (chave, valor) => MapEntry(chave, '$valor'),
        ),
      );
}

class SessaoAtiva {
  const SessaoAtiva({
    required this.id,
    required this.atual,
    required this.dispositivo,
    required this.criadaEm,
    required this.expiraEm,
  });

  final String id;
  final bool atual;
  final String dispositivo;
  final DateTime criadaEm;
  final DateTime expiraEm;

  factory SessaoAtiva.fromJson(Map<String, dynamic> json) => SessaoAtiva(
    id: json['id'] as String,
    atual: json['atual'] == true,
    dispositivo: json['dispositivo'] as String? ?? 'Dispositivo',
    criadaEm: DateTime.parse(json['criada_em'] as String),
    expiraEm: DateTime.parse(json['expira_em'] as String),
  );
}

class AdminCadastro {
  const AdminCadastro({
    required this.id,
    required this.nome,
    required this.email,
    required this.cpf,
    required this.rg,
    required this.dataNascimento,
    required this.telefone,
    required this.cnhNumero,
    required this.cnhValidade,
    required this.cnhCategoria,
    required this.nomeContatoEmergencia,
    required this.telefoneContatoEmergencia,
    required this.cep,
    required this.logradouro,
    required this.numeroEndereco,
    required this.complemento,
    required this.cidade,
    required this.uf,
    required this.status,
    this.motivoRejeicao,
    required this.documentos,
  });

  final int id;
  final String nome;
  final String email;
  final String cpf;
  final String rg;
  final String dataNascimento;
  final String telefone;
  final String cnhNumero;
  final String cnhValidade;
  final String cnhCategoria;
  final String nomeContatoEmergencia;
  final String telefoneContatoEmergencia;
  final String cep;
  final String logradouro;
  final String numeroEndereco;
  final String complemento;
  final String cidade;
  final String uf;
  final String status;
  final String? motivoRejeicao;
  final Map<String, String> documentos;

  factory AdminCadastro.fromJson(Map<String, dynamic> json) => AdminCadastro(
    id: json['id'] as int,
    nome: json['nome'] as String,
    email: json['email'] as String,
    cpf: json['cpf'] as String,
    rg: json['rg'] as String,
    dataNascimento: '${json['data_nascimento'] ?? ''}',
    telefone: json['telefone'] as String,
    cnhNumero: json['cnh_numero'] as String? ?? '',
    cnhValidade: '${json['cnh_validade'] ?? ''}',
    cnhCategoria: '${json['cnh_categoria'] ?? ''}',
    nomeContatoEmergencia: '${json['nome_contato_emergencia'] ?? ''}',
    telefoneContatoEmergencia: '${json['telefone_contato_emergencia'] ?? ''}',
    cep: '${json['cep'] ?? ''}',
    logradouro: '${json['logradouro'] ?? ''}',
    numeroEndereco: '${json['numero_endereco'] ?? ''}',
    complemento: '${json['complemento'] ?? ''}',
    cidade: '${json['cidade'] ?? ''}',
    uf: '${json['uf'] ?? ''}',
    status: json['status'] as String,
    motivoRejeicao: json['motivo_rejeicao'] as String?,
    documentos: (json['documentos'] as Map<String, dynamic>? ?? {}).map(
      (chave, valor) => MapEntry(chave, valor as String),
    ),
  );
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
    String? Function()? lerToken,
    void Function(String)? salvarToken,
    void Function()? removerToken,
  }) : _client = client ?? http.Client(),
       _lerToken = lerToken ?? sessao.lerTokenSessao,
       _salvarToken = salvarToken ?? sessao.salvarTokenSessao,
       _removerToken = removerToken ?? sessao.removerTokenSessao,
       _baseUrl = (baseUrl ?? ApiConfig.baseUrl).replaceFirst(
         RegExp(r'/+$'),
         '',
       );

  final http.Client _client;
  final String? Function() _lerToken;
  final void Function(String) _salvarToken;
  final void Function() _removerToken;
  final String _baseUrl;
  String? _accessToken;
  String? _cadastroUploadToken;
  int? _usuarioId;
  final Set<VoidCallback> _sessionExpiredListeners = <VoidCallback>{};

  bool get autenticado => _accessToken != null;
  int? get usuarioId => _usuarioId;
  Map<String, String> get headersAutenticacao => _headers;
  String get baseUrl => _baseUrl;

  /// Registra a camada de navegação para que uma resposta 401 remova a
  /// sessão local e descarte imediatamente as áreas privadas da interface.
  void addSessionExpiredListener(VoidCallback listener) {
    _sessionExpiredListeners.add(listener);
  }

  void removeSessionExpiredListener(VoidCallback listener) {
    _sessionExpiredListeners.remove(listener);
  }

  void _invalidarSessaoPor401() {
    final haviaSessao =
        _accessToken != null || (_lerToken()?.trim().isNotEmpty ?? false);
    if (!haviaSessao) return;
    encerrarSessao();
    for (final listener in List<VoidCallback>.of(_sessionExpiredListeners)) {
      listener();
    }
  }

  Future<void> checkServerStatus() async {
    late final http.Response resposta;
    try {
      resposta = await _client
          .get(Uri.parse('$_baseUrl/api/status'), headers: _headers)
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw AuthApiException(
        'Não foi possível conectar a $_baseUrl/api/status. '
        'Confirme se o backend Flask está ativo e acessível.',
      );
    } on TimeoutException {
      throw AuthApiException(
        'Sem resposta de $_baseUrl/api/status após 15 segundos.',
      );
    }

    if (resposta.statusCode != 200) {
      throw AuthApiException(
        'O servidor retornou o status HTTP ${resposta.statusCode}.',
      );
    }
  }

  void encerrarSessao() {
    _removerToken();
    _accessToken = null;
    _cadastroUploadToken = null;
    _usuarioId = null;
  }

  Future<void> sair() async {
    try {
      if (autenticado) await postAutenticado('/auth/logout', const {});
    } finally {
      encerrarSessao();
    }
  }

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
    final perfil = usuario is Map<String, dynamic> ? usuario['perfil'] : null;
    if (tipo == 'funcionario' &&
        usuario is Map<String, dynamic> &&
        perfil == null) {
      throw const AuthApiException(
        'O backend está desatualizado: publique a versão que retorna o perfil '
        'FUNCIONARIO ou ADMINISTRADOR no login.',
      );
    }
    if (usuario is! Map<String, dynamic> ||
        usuario['id'] is! int ||
        usuario['nome'] is! String ||
        usuario['email'] is! String ||
        (tipo != 'cliente' && tipo != 'funcionario') ||
        (tipo == 'funcionario' &&
            perfil != 'FUNCIONARIO' &&
            perfil != 'ADMINISTRADOR')) {
      throw const AuthApiException(
        'A API retornou uma resposta de login inválida.',
      );
    }
    final token = resposta['access_token'];
    if (token is! String || token.isEmpty) {
      throw const AuthApiException(
        'A API não retornou um token de acesso válido.',
      );
    }
    _accessToken = token;
    _usuarioId = usuario['id'] as int;
    _salvarToken(token);

    return UsuarioAutenticado(
      id: usuario['id'] as int,
      nome: usuario['nome'] as String,
      email: usuario['email'] as String,
      tipo: tipo == 'cliente' ? TipoUsuario.cliente : TipoUsuario.funcionario,
      perfilFuncionario: switch (perfil) {
        'FUNCIONARIO' => PerfilFuncionario.funcionario,
        'ADMINISTRADOR' => PerfilFuncionario.administrador,
        _ => null,
      },
      nivelAcessoAdmin: usuario['nivel_acesso_admin'] as String?,
    );
  }

  Future<UsuarioAutenticado?> restaurarSessao() async {
    final token = _lerToken();
    if (token == null || token.isEmpty) return null;
    try {
      final resposta = await _client
          .get(
            Uri.parse('$_baseUrl/auth/sessao'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(const Duration(seconds: 15));
      if (resposta.statusCode == 401 || resposta.statusCode == 403) {
        if (resposta.statusCode == 401) {
          _invalidarSessaoPor401();
        } else {
          _removerToken();
        }
        return null;
      }
      if (resposta.statusCode != 200) return null;
      final dados = _validarResposta(resposta);
      final usuario = dados['usuario'];
      final tipo = dados['tipo_usuario'];
      if (usuario is! Map<String, dynamic> ||
          usuario['id'] is! int ||
          usuario['nome'] is! String ||
          usuario['email'] is! String ||
          (tipo != 'cliente' && tipo != 'funcionario') ||
          (tipo == 'funcionario' &&
              usuario['perfil'] != 'FUNCIONARIO' &&
              usuario['perfil'] != 'ADMINISTRADOR')) {
        return null;
      }
      _accessToken = token;
      _usuarioId = usuario['id'] as int;
      return UsuarioAutenticado(
        id: usuario['id'] as int,
        nome: usuario['nome'] as String,
        email: usuario['email'] as String,
        tipo: tipo == 'cliente' ? TipoUsuario.cliente : TipoUsuario.funcionario,
        perfilFuncionario: usuario['perfil'] == 'ADMINISTRADOR'
            ? PerfilFuncionario.administrador
            : usuario['perfil'] == 'FUNCIONARIO'
            ? PerfilFuncionario.funcionario
            : null,
        nivelAcessoAdmin: usuario['nivel_acesso_admin'] as String?,
      );
    } on TimeoutException {
      return null;
    } on http.ClientException {
      return null;
    } on AuthApiException {
      return null;
    }
  }

  Future<void> solicitarRecuperacaoSenha({required String email}) async {
    final resposta = await _post('/auth/recuperacao', {'email': email});
    if (resposta['message'] is! String) {
      throw const AuthApiException(
        'A API retornou uma resposta inesperada para a recuperação de senha.',
      );
    }
  }

  Future<void> validarRecuperacaoSenha({
    required String token,
    required String email,
  }) async {
    final resposta = await _post('/auth/recuperacao/validar', {
      'token': token,
      'email': email,
    });
    if (resposta['message'] is! String) {
      throw const AuthApiException(
        'A API retornou uma resposta inesperada ao validar o token.',
      );
    }
  }

  Future<void> confirmarRecuperacaoSenha({
    required String email,
    required String token,
    required String novaSenha,
  }) async {
    final resposta = await _post('/auth/recuperacao/confirmar', {
      'email': email,
      'token': token,
      'nova_senha': novaSenha,
    });
    if (resposta['message'] is! String) {
      throw const AuthApiException(
        'A API retornou uma resposta inesperada ao redefinir a senha.',
      );
    }
  }

  Future<List<AdminCadastro>> listarCadastrosAdmin({
    String status = 'PENDENTE',
  }) async {
    final resposta = await get('/admin/cadastros?status=$status');
    final cadastros = resposta['cadastros'];
    if (cadastros is! List) {
      throw const AuthApiException(
        'A API retornou uma fila de cadastros inválida.',
      );
    }
    return [
      for (final cadastro in cadastros)
        if (cadastro is Map<String, dynamic>) AdminCadastro.fromJson(cadastro),
    ];
  }

  Future<Map<String, dynamic>> obterDashboardAdmin() async {
    final resposta = await get('/admin/dashboard');
    if (resposta['vendas_mes'] is! num ||
        resposta['motos_cadastradas'] is! num ||
        resposta['vendedores'] is! List) {
      throw const AuthApiException('A API retornou um dashboard inválido.');
    }

    return resposta;
  }

  Future<List<Map<String, dynamic>>> listarAnunciosMotos() async {
    final resposta = await get('/catalogo-motos');
    final anuncios = resposta['anuncios'];
    if (anuncios is! List) {
      throw const AuthApiException('A API retornou anúncios inválidos.');
    }
    return [
      for (final anuncio in anuncios)
        if (anuncio is Map<String, dynamic>) anuncio,
    ];
  }

  Future<void> salvarAnuncioMoto(Map<String, Object?> anuncio) async {
    await postAutenticado('/catalogo-motos', anuncio);
  }

  Future<void> removerAnuncioMoto(String id) async {
    late final http.Response resposta;
    try {
      resposta = await _client
          .delete(
            Uri.parse('$_baseUrl/catalogo-motos/${Uri.encodeComponent(id)}'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw AuthApiException(
        'Não foi possível conectar a $_baseUrl/catalogo-motos.',
      );
    } on TimeoutException {
      throw const AuthApiException(
        'Sem resposta da API ao remover o anúncio após 15 segundos.',
      );
    }
    _validarResposta(resposta);
  }

  Future<void> decidirCadastroAdmin({
    required int idCliente,
    required String status,
    String? motivoRejeicao,
  }) async {
    final dados = <String, Object?>{'status': status};
    if (motivoRejeicao != null) dados['motivo_rejeicao'] = motivoRejeicao;
    await putAutenticado('/admin/cadastros/$idCliente/status', dados);
  }

  Future<int> cadastrarCliente(Map<String, Object?> dados) async {
    final resposta = await _post('/auth/cadastro', dados);
    final id = resposta['id_cliente'];
    if (id is! int) {
      throw const AuthApiException(
        'A API cadastrou a conta, mas retornou uma resposta inválida.',
      );
    }
    final uploadToken = resposta['upload_token'];
    if (uploadToken is! String || uploadToken.isEmpty) {
      throw const AuthApiException(
        'A API cadastrou a conta, mas não autorizou o envio dos documentos.',
      );
    }
    _cadastroUploadToken = uploadToken;

    return id;
  }

  Future<PerfilAutenticado> obterPerfil() async {
    final resposta = await get('/auth/me');
    return PerfilAutenticado.fromJson(resposta);
  }

  Future<void> atualizarPerfil(Map<String, Object?> dados) async {
    final id = _usuarioId;
    if (id == null) throw const AuthApiException('Sessão não autenticada.');
    await putAutenticado('/clientes/$id', dados);
  }

  Future<void> atualizarNomeFuncionario(String nome) async {
    await patchAutenticado('/auth/funcionario/perfil', {'nome': nome});
  }

  Future<List<SessaoAtiva>> listarSessoes() async {
    final resposta = await get('/auth/sessoes');
    final sessoes = resposta['sessoes'];
    if (sessoes is! List) {
      throw const AuthApiException('A API retornou sessões inválidas.');
    }
    return [
      for (final sessao in sessoes)
        if (sessao is Map<String, dynamic>) SessaoAtiva.fromJson(sessao),
    ];
  }

  Future<void> alterarSenha({
    required String senhaAtual,
    required String novaSenha,
  }) async {
    await postAutenticado('/auth/senha', {
      'senha_atual': senhaAtual,
      'nova_senha': novaSenha,
    });
    encerrarSessao();
  }

  Future<void> enviarFotosCliente({
    required int idCliente,
    required Uint8List frenteCnh,
    required Uint8List versoCnh,
    required Uint8List rosto,
  }) async {
    final uploadToken = _cadastroUploadToken;
    if (uploadToken == null) {
      throw const AuthApiException(
        'A autorização para envio dos documentos expirou. Envie o cadastro novamente.',
      );
    }
    final requisicao =
        http.MultipartRequest(
            'POST',
            Uri.parse('$_baseUrl/auth/fotos/$idCliente'),
          )
          ..headers['Authorization'] = 'Bearer $uploadToken'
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
        'Não foi possível conectar à API Flask para enviar as fotos. Confira se o servidor está ativo e acessível pelo dispositivo.',
      );
    } on TimeoutException {
      throw const AuthApiException('O envio das fotos excedeu o tempo limite.');
    }

    final respostaCompleta = await http.Response.fromStream(resposta);
    _validarResposta(respostaCompleta);
    _cadastroUploadToken = null;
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
        'Confirme se o backend Flask está ativo e acessível.',
      );
    } on TimeoutException {
      throw AuthApiException(
        'Sem resposta de $_baseUrl$caminho após 15 segundos. '
        'Confirme se o backend Flask está ativo e acessível.',
      );
    }

    return _validarResposta(resposta);
  }

  Future<Map<String, dynamic>> get(String caminho) async {
    late final http.Response resposta;
    try {
      resposta = await _client
          .get(Uri.parse('$_baseUrl$caminho'), headers: _headers)
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw AuthApiException(
        'Não foi possível conectar a $_baseUrl$caminho. '
        'Confirme se o backend está ativo e acessível.',
      );
    } on TimeoutException {
      throw AuthApiException(
        'Sem resposta de $_baseUrl$caminho após 15 segundos.',
      );
    }
    return _validarResposta(resposta);
  }

  Future<Map<String, dynamic>> postAutenticado(
    String caminho,
    Map<String, Object?> dados,
  ) async {
    late final http.Response resposta;
    try {
      resposta = await _client
          .post(
            Uri.parse('$_baseUrl$caminho'),
            headers: _headers,
            body: jsonEncode(dados),
          )
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw AuthApiException(
        'Não foi possível conectar a $_baseUrl$caminho. '
        'Confirme se o backend está ativo e acessível.',
      );
    } on TimeoutException {
      throw AuthApiException(
        'Sem resposta de $_baseUrl$caminho após 15 segundos.',
      );
    }

    return _validarResposta(resposta);
  }

  Future<Map<String, dynamic>> putAutenticado(
    String caminho,
    Map<String, Object?> dados,
  ) async {
    late final http.Response resposta;
    try {
      resposta = await _client
          .put(
            Uri.parse('$_baseUrl$caminho'),
            headers: _headers,
            body: jsonEncode(dados),
          )
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw AuthApiException(
        'Não foi possível conectar a $_baseUrl$caminho. '
        'Confirme se o backend está ativo e acessível.',
      );
    } on TimeoutException {
      throw AuthApiException(
        'Sem resposta de $_baseUrl$caminho após 15 segundos.',
      );
    }
    return _validarResposta(resposta);
  }

  Future<Map<String, dynamic>> deleteAutenticado(String caminho) async {
    late final http.Response resposta;
    try {
      resposta = await _client
          .delete(Uri.parse('$_baseUrl$caminho'), headers: _headers)
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw AuthApiException(
        'Não foi possível conectar a $_baseUrl$caminho. '
        'Confirme se o backend está ativo e acessível.',
      );
    } on TimeoutException {
      throw AuthApiException(
        'Sem resposta de $_baseUrl$caminho após 15 segundos.',
      );
    }
    return _validarResposta(resposta);
  }

  Future<Map<String, dynamic>> patchAutenticado(
    String caminho,
    Map<String, Object?> dados,
  ) async {
    late final http.Response resposta;
    try {
      resposta = await _client
          .patch(
            Uri.parse('$_baseUrl$caminho'),
            headers: _headers,
            body: jsonEncode(dados),
          )
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw AuthApiException(
        'Não foi possível conectar a $_baseUrl$caminho. '
        'Confirme se o backend está ativo e acessível.',
      );
    } on TimeoutException {
      throw AuthApiException(
        'Sem resposta de $_baseUrl$caminho após 15 segundos.',
      );
    }
    return _validarResposta(resposta);
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
  };

  Future<Uint8List> arquivoAutenticado(
    String caminho, {
    Map<String, Object?>? dados,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl$caminho');
      final resposta =
          await (dados == null
                  ? _client.get(uri, headers: _headers)
                  : _client.post(
                      uri,
                      headers: _headers,
                      body: jsonEncode(dados),
                    ))
              .timeout(const Duration(seconds: 30));
      if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
        _validarResposta(resposta);
      }
      return resposta.bodyBytes;
    } on TimeoutException {
      throw const AuthApiException(
        'O arquivo não respondeu a tempo. Tente novamente.',
      );
    } on http.ClientException {
      throw const AuthApiException(
        'Não foi possível carregar o arquivo protegido.',
      );
    }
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
      if (resposta.statusCode == 401) _invalidarSessaoPor401();
      final erro = corpo['error'];
      throw AuthApiException(
        erro is String ? erro : 'A API recusou a solicitação.',
      );
    }
    return corpo;
  }
}

final AuthApi authApi = AuthApi();
