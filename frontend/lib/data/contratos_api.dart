import 'auth_api.dart';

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

  factory Contrato.fromJson(Map<String, dynamic> json) => Contrato(
    id: json['id_locacao'] as int,
    codigo: json['codigo_contrato'] as String,
    clienteId: json['id_cliente'] as int,
    motocicletaId: json['id_motocicleta'] as int,
    inicio: json['data_hora_inicio'] as String,
    devolucaoPrevista: json['data_hora_devolucao_prevista'] as String,
    valorBase: (json['valor_base_locacao'] as num).toDouble(),
    quantidadeDiarias: json['quantidade_diarias'] as int,
    status: json['status_locacao'] as String,
  );
}

class ContratosApi {
  ContratosApi({AuthApi? auth}) : _auth = auth ?? authApi;

  final AuthApi _auth;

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
