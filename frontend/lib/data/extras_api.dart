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
    // MySQL pode serializar DECIMAL/SUM como texto (por exemplo, "100" e
    // "50.00"). Normalize os valores antes de validar para aceitar tanto a
    // resposta numérica quanto a resposta textual da API.
    final id = _asInt(json['id_extra']);
    final valor = _asNum(json['valor_diaria']);
    final disponivel = _asInt(json['quantidade_disponivel']);
    if (id == null || valor == null || disponivel == null) {
      throw const AuthApiException('A API retornou extras inválidos.');
    }
    return EquipamentoExtra(
      id: id,
      codigo: json['codigo'] as String? ?? '',
      nome: json['nome'] as String? ?? 'Equipamento extra',
      descricao: json['descricao'] as String?,
      valorDiaria: valor,
      quantidadeTotal: _asInt(json['quantidade_total']) ?? 0,
      quantidadeReservada: _asInt(json['quantidade_reservada']) ?? 0,
      quantidadeDisponivel: disponivel,
      fotos: (json['fotos'] as List<Object?>? ?? const [])
          .whereType<String>()
          .map((foto) => Uint8List.fromList(base64Decode(foto)))
          .toList(),
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static num? _asNum(Object? value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }
}

class ExtrasApi {
  ExtrasApi({AuthApi? auth}) : _auth = auth ?? authApi;

  final AuthApi _auth;

  Future<List<EquipamentoExtra>> listarDisponiveis() async {
    final resposta = await _auth.get('/extras');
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
    final resposta = await _auth.get('/extras/admin');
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
    await _auth.postAutenticado('/extras/admin', {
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
    await _auth.patchAutenticado('/extras/admin/$id', dados);
  }

  Future<void> excluir(int id) async {
    await _auth.deleteAutenticado('/extras/admin/$id');
  }
}

final ExtrasApi extrasApi = ExtrasApi();
