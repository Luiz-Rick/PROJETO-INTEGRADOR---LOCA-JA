import 'dart:convert';
import 'dart:typed_data';

import 'api_autenticacao.dart';

class EquipamentoExtra {
  const EquipamentoExtra({
    required this.id,
    required this.codigo,
    required this.nome,
    required this.descricao,
    required this.valorDiaria,
    this.quantidadeTotal = 0,
    this.quantidadeReservada = 0,
    required this.quantidadeDisponivel,
    this.fotos = const [],
  });

  final int id;
  final String codigo;
  final String nome;
  final String? descricao;
  final num valorDiaria;
  final int quantidadeTotal;
  final int quantidadeReservada;
  final int quantidadeDisponivel;
  final List<Uint8List> fotos;

  factory EquipamentoExtra.fromJson(Map<String, dynamic> json) {
    final id = json['id_extra'];
    final valor = json['valor_diaria'] is num
        ? json['valor_diaria'] as num
        : num.tryParse(json['valor_diaria']?.toString() ?? '');
    final disponivel = json['quantidade_disponivel'];
    if (id is! int || valor is! num || disponivel is! num) {
      throw const AuthApiException('A API retornou extras inválidos.');
    }
    return EquipamentoExtra(
      id: id,
      codigo: json['codigo'] as String? ?? '',
      nome: json['nome'] as String? ?? 'Equipamento extra',
      descricao: json['descricao'] as String?,
      valorDiaria: valor,
      quantidadeTotal: (json['quantidade_total'] as num?)?.toInt() ?? 0,
      quantidadeReservada: (json['quantidade_reservada'] as num?)?.toInt() ?? 0,
      quantidadeDisponivel: disponivel.toInt(),
      fotos: (json['fotos'] as List<Object?>? ?? const [])
          .whereType<String>()
          .map((foto) => Uint8List.fromList(base64Decode(foto)))
          .toList(),
    );
  }
}

class ExtrasApi {
  Future<List<EquipamentoExtra>> listarDisponiveis() async {
    final resposta = await authApi.get('/extras');
    final itens = resposta['extras'];
    if (itens is! List) {
      throw const AuthApiException('A API retornou extras inválidos.');
    }
    return [
      for (final item in itens)
        if (item is Map<String, dynamic>) EquipamentoExtra.fromJson(item),
    ];
  }

  Future<List<EquipamentoExtra>> listarAdmin() async {
    final resposta = await authApi.get('/extras/admin');
    final itens = resposta['extras'];
    if (itens is! List) {
      throw const AuthApiException('A API retornou extras inválidos.');
    }
    return [
      for (final item in itens)
        if (item is Map<String, dynamic>) EquipamentoExtra.fromJson(item),
    ];
  }

  Future<void> criar({
    required String codigo,
    required String nome,
    required String descricao,
    required num valorDiaria,
    required int quantidadeTotal,
    List<Uint8List> fotos = const [],
  }) async {
    await authApi.postAutenticado('/extras/admin', {
      'codigo': codigo,
      'nome': nome,
      'descricao': descricao,
      'valor_diaria': valorDiaria,
      'quantidade_total': quantidadeTotal,
      'fotos': [for (final foto in fotos) base64Encode(foto)],
    });
  }

  Future<void> editar(
    int id, {
    String? nome,
    String? descricao,
    num? valorDiaria,
    int? quantidadeTotal,
    bool? ativo,
    List<Uint8List>? fotos,
  }) async {
    final dados = <String, Object?>{};
    if (nome != null) dados['nome'] = nome;
    if (descricao != null) dados['descricao'] = descricao;
    if (valorDiaria != null) dados['valor_diaria'] = valorDiaria;
    if (quantidadeTotal != null) dados['quantidade_total'] = quantidadeTotal;
    if (ativo != null) dados['ativo'] = ativo;
    if (fotos != null)
      dados['fotos'] = [for (final foto in fotos) base64Encode(foto)];
    await authApi.patchAutenticado('/extras/admin/$id', dados);
  }
}

final ExtrasApi extrasApi = ExtrasApi();
