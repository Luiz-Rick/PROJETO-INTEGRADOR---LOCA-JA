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
    this.statusPagamento = 'SEM_PAGAMENTO',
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
  final String statusPagamento;
  final bool documentoEmitido;
  final bool contratoAssinado;

  factory Contrato.fromJson(Map<String, dynamic> json) => Contrato(
    id: json['id_locacao'] as int,
    codigo: json['codigo_contrato'] as String,
    clienteId: json['id_cliente'] as int,
    motocicletaId: json['id_motocicleta'] as int,
    inicio: json['data_hora_inicio'] as String,
    devolucaoPrevista: json['data_hora_devolucao_prevista'] as String,
    valorBase: double.parse('${json['valor_base_locacao']}'),
    quantidadeDiarias: json['quantidade_diarias'] as int,
    status: json['status_locacao'] as String,
    statusPagamento: json['status_pagamento'] as String? ?? 'SEM_PAGAMENTO',
    documentoEmitido:
        json['documento_emitido'] == true || json['documento_emitido'] == 1,
    contratoAssinado:
        json['contrato_assinado'] == true || json['contrato_assinado'] == 1,
  );
}

class ContratosApi {
  ContratosApi({AuthApi? auth}) : _auth = auth ?? authApi;

  final AuthApi _auth;

  Future<Contrato> reservar({
    required String anuncioId,
    required DateTime inicio,
    required DateTime devolucao,
    List<Map<String, int>> extras = const [],
  }) async {
    final dados = <String, Object?>{
      'id_anuncio': anuncioId,
      'data_hora_inicio': inicio.toUtc().toIso8601String(),
      'data_hora_devolucao_prevista': devolucao.toUtc().toIso8601String(),
    };
    if (extras.isNotEmpty) dados['extras'] = extras;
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
