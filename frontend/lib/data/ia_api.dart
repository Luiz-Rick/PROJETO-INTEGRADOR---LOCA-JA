import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class IaApiException implements Exception {
  const IaApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class IaApi {
  IaApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = (baseUrl ?? ApiConfig.baseUrl).replaceFirst(
        RegExp(r'/+$'),
        '',
      );

  final http.Client _client;
  final String _baseUrl;

  Future<String> perguntar(String pergunta) async {
    late final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$_baseUrl/ia/chat'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'pergunta': pergunta}),
          )
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const IaApiException(
        'A LocaAI demorou para responder. Tente novamente.',
      );
    } on http.ClientException {
      throw const IaApiException('Não foi possível conectar à LocaAI.');
    }
    Map<String, dynamic> data;
    try {
      data = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const IaApiException('Resposta inválida da LocaAI.');
    }
    if (response.statusCode != 200) {
      throw IaApiException(
        data['error'] is String
            ? data['error'] as String
            : 'LocaAI indisponível.',
      );
    }
    final answer = data['resposta'];
    if (answer is! String || answer.trim().isEmpty) {
      throw const IaApiException('A LocaAI não retornou uma resposta.');
    }
    return answer.trim();
  }
}

final IaApi iaApi = IaApi();
