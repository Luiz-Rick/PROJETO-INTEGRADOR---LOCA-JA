import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'auth_session_store.dart' as sessao;
import 'api_autenticacao.dart';

class PagamentoCheckout {
  const PagamentoCheckout({
    required this.idPagamento,
    required this.initPoint,
    required this.preferenceId,
  });

  final int idPagamento;
  final String initPoint;
  final String preferenceId;

  factory PagamentoCheckout.fromJson(Map<String, dynamic> json) =>
      PagamentoCheckout(
        idPagamento: json['id_pagamento'] as int,
        initPoint: json['init_point'] as String,
        preferenceId: json['preference_id'] as String,
      );
}

class StatusPagamento {
  const StatusPagamento({
    required this.idPagamento,
    required this.status,
  });

  final int idPagamento;
  final String status;

  factory StatusPagamento.fromJson(Map<String, dynamic> json) =>
      StatusPagamento(
        idPagamento: json['id_pagamento'] as int,
        status: json['status'] as String,
      );
}

class PagamentosApi {
  PagamentosApi({
    http.Client? client,
    String? baseUrl,
  }) : _client = client ?? http.Client(),
       _baseUrl =
           (baseUrl ?? ApiConfig.baseUrl).replaceFirst(RegExp(r'/+$'), '');

  final http.Client _client;
  final String _baseUrl;

  Future<List<Map<String, dynamic>>> listar() async {
    final resposta = await _client
        .get(Uri.parse('$_baseUrl/pagamentos'), headers: _headers)
        .timeout(const Duration(seconds: 15));
    final body = jsonDecode(resposta.body) as Map<String, dynamic>;
    if (resposta.statusCode != 200 || body['pagamentos'] is! List) {
      throw AuthApiException(
        body['error'] as String? ?? 'Nao foi possivel carregar os pagamentos.',
      );
    }
    return (body['pagamentos'] as List)
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> solicitarReembolso(int locacaoId) async {
    final resposta = await _client
        .post(
          Uri.parse('$_baseUrl/api/pagamentos/locacoes/$locacaoId/reembolso'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 20));
    final body = jsonDecode(resposta.body) as Map<String, dynamic>;
    if (resposta.statusCode != 200) {
      throw AuthApiException(
        body['error'] as String? ?? 'Não foi possível solicitar o reembolso.',
      );
    }
  }

  Map<String, String> get _headers {
    final token = sessao.lerTokenSessao();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<PagamentoCheckout> criarCheckout({
    required int locacaoId,
  }) async {
    late final http.Response resposta;
    try {
      resposta = await _client
          .post(
            Uri.parse('$_baseUrl/api/pagamentos/checkout'),
            headers: _headers,
            body: jsonEncode({
              'id_locacao': locacaoId,
              'chave_idempotencia':
                  'mp-$locacaoId-${DateTime.now().millisecondsSinceEpoch}',
            }),
          )
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw AuthApiException('Tempo excedido ao iniciar o pagamento.');
    } on http.ClientException {
      throw AuthApiException('Nao foi possivel conectar ao servidor.');
    }

    final body = jsonDecode(resposta.body) as Map<String, dynamic>;
    if (resposta.statusCode != 201 && resposta.statusCode != 200) {
      throw AuthApiException(
        body['error'] as String? ?? 'Nao foi possivel iniciar o pagamento.',
      );
    }
    if (body['init_point'] != null) {
      return PagamentoCheckout.fromJson(body);
    }
    throw AuthApiException('Preferencia criada sem URL de checkout.');
  }

  Future<StatusPagamento> consultarStatus(int idPagamento) async {
    late final http.Response resposta;
    try {
      resposta = await _client
          .get(
            Uri.parse('$_baseUrl/api/pagamentos/$idPagamento/status'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw AuthApiException('Tempo excedido ao consultar o pagamento.');
    } on http.ClientException {
      throw AuthApiException('Nao foi possivel consultar o pagamento.');
    }

    final body = jsonDecode(resposta.body) as Map<String, dynamic>;
    if (resposta.statusCode != 200) {
      throw AuthApiException(
        body['error'] as String? ?? 'Pagamento nao encontrado.',
      );
    }
    return StatusPagamento.fromJson(body);
  }
}

final PagamentosApi pagamentosApi = PagamentosApi();
