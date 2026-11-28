import 'dart:convert';
import 'dart:typed_data';

import 'api_autenticacao.dart';

class Contrato {
  const Contrato({
    required this.id,
    required this.codigo,
    required this.clienteId,
    required this.motocicletaId,
    required this.inicio,
    required this.devolucaoPrevista,
    required this.valorBase,
    required this.quantidadeDiarias,
    required this.status,
    this.clienteNome,
    this.motocicletaNome,
    this.statusPagamento = 'SEM_PAGAMENTO',
    this.pagamentoConfirmadoEm,
    this.documentoEmitido = false,
    this.contratoAssinado = false,
  });

  final int id;
  final String codigo;
  final int clienteId;
  final int motocicletaId;
  final String inicio;
  final String devolucaoPrevista;
  final double valorBase;
  final int quantidadeDiarias;
  final String status;
  final String? clienteNome;
  final String? motocicletaNome;
  final String statusPagamento;
  final String? pagamentoConfirmadoEm;
  final bool documentoEmitido;
  final bool contratoAssinado;

  factory Contrato.fromJson(Map<String, dynamic> json) {
    int intValue(String key) {
      final value = json[key];
      if (value is int) return value;
      if (value is num) return value.toInt();
      final parsed = int.tryParse('$value');
      if (parsed != null) return parsed;
      throw FormatException('Campo $key inválido.');
    }

    String stringValue(String key) {
      final value = json[key];
      if (value == null || '$value'.trim().isEmpty) {
        throw FormatException('Campo $key ausente.');
      }
      return '$value';
    }

    bool boolValue(String key) {
      final value = json[key];
      return value == true || value == 1 || value == '1' || value == 'true';
    }

    final valor = json['valor_base_locacao'];
    final valorBase = valor is num
        ? valor.toDouble()
        : double.tryParse('$valor');
    if (valorBase == null || !valorBase.isFinite) {
      throw const FormatException('Campo valor_base_locacao inválido.');
    }
    return Contrato(
      id: intValue('id_locacao'),
      codigo: stringValue('codigo_contrato'),
      clienteId: intValue('id_cliente'),
      motocicletaId: intValue('id_motocicleta'),
      inicio: stringValue('data_hora_inicio'),
      devolucaoPrevista: stringValue('data_hora_devolucao_prevista'),
      valorBase: valorBase,
      quantidadeDiarias: intValue('quantidade_diarias'),
      status: stringValue('status_locacao'),
      clienteNome: json['nome_cliente']?.toString(),
      motocicletaNome: json['motocicleta']?.toString(),
      statusPagamento: json['status_pagamento'] == null
          ? 'SEM_PAGAMENTO'
          : '${json['status_pagamento']}',
      pagamentoConfirmadoEm: json['pagamento_confirmado_em']?.toString(),
      documentoEmitido: boolValue('documento_emitido'),
      contratoAssinado: boolValue('contrato_assinado'),
    );
  }
}

class ContratosApi {
  ContratosApi({AuthApi? auth}) : _auth = auth ?? authApi;

  final AuthApi _auth;

  Future<Contrato> reservar({
    required String anuncioId,
    required DateTime inicio,
    required DateTime devolucao,
    List<Map<String, int>> extras = const [],
    String formaPagamento = 'CARTAO_CREDITO',
  }) async {
    final dados = <String, Object?>{
      'id_anuncio': anuncioId,
      'data_hora_inicio': inicio.toUtc().toIso8601String(),
      'data_hora_devolucao_prevista': devolucao.toUtc().toIso8601String(),
    };
    if (extras.isNotEmpty) dados['extras'] = extras;
    dados['forma_garantia_caucao'] = formaPagamento;
    final resposta = await _auth.postAutenticado('/reservas', dados);
    return Contrato.fromJson(
      Map<String, dynamic>.from(resposta['reserva'] as Map),
    );
  }

  Future<Map<String, dynamic>> documento(int locacaoId) async {
    final resposta = await _auth.postAutenticado(
      '/contratos/locacoes/$locacaoId/documento',
      {},
    );
    return Map<String, dynamic>.from(resposta['documento'] as Map);
  }

  Future<Map<String, dynamic>> assinar({
    required String documentoId,
    required String hash,
    required String senha,
    required Uint8List foto,
    Uint8List? assinaturaManuscrita,
    String tipoAssinatura = 'DESENHADA',
    String? nomeAssinatura,
    required Map<String, Object?> localizacao,
    required bool aceito,
  }) async {
    final dados = <String, Object?>{
      'sha256_documento': hash,
      'senha': senha,
      'foto_base64': base64Encode(foto),
      'assinatura_manuscrita_base64': assinaturaManuscrita == null
          ? null
          : base64Encode(assinaturaManuscrita),
      'tipo_assinatura': tipoAssinatura,
      'localizacao': localizacao,
      'aceito': aceito,
    };
    if (nomeAssinatura != null) dados['nome_assinatura'] = nomeAssinatura;
    final resposta = await _auth.postAutenticado(
      '/contratos/documentos/$documentoId/assinar',
      dados,
    );
    return Map<String, dynamic>.from(resposta['assinatura'] as Map);
  }

  Future<Uint8List> baixarPdf(String documentoId, {bool assinado = false}) =>
      _auth.arquivoAutenticado(
        '/contratos/documentos/$documentoId/pdf?assinado=$assinado',
      );

  Future<Uint8List> baixarManifesto(String documentoId) =>
      _auth.arquivoAutenticado('/contratos/documentos/$documentoId/manifesto');

  Future<List<Contrato>> listar() async {
    final resposta = await _auth.get('/locacoes');
    final dados = resposta['locacoes'];
    if (dados is! List) {
      throw const AuthApiException(
        'A API retornou contratos em formato inválido.',
      );
    }
    return dados
        .whereType<Map>()
        .map((item) => Contrato.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<Contrato> criar({
    required int clienteId,
    required int motocicletaId,
    required String inicio,
    required String devolucaoPrevista,
    required double valorDiaria,
    required int quantidadeDiarias,
    required double valorFranquia,
  }) async {
    final resposta = await _auth.postAutenticado('/locacoes', {
      'id_cliente': clienteId,
      'id_motocicleta': motocicletaId,
      'data_hora_inicio': inicio,
      'data_hora_devolucao_prevista': devolucaoPrevista,
      'valor_diaria_contratada': valorDiaria,
      'quantidade_diarias': quantidadeDiarias,
      'valor_franquia_contratada': valorFranquia,
    });
    final contrato = resposta['locacao'];
    if (contrato is! Map) {
      throw const AuthApiException('A API não retornou o contrato criado.');
    }
    return Contrato.fromJson(Map<String, dynamic>.from(contrato));
  }
}

final ContratosApi contratosApi = ContratosApi();
