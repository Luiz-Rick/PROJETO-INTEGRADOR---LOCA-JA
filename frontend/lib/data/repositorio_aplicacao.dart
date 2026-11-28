import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'motos.dart' as moto_data;
import 'api_autenticacao.dart';
import 'storage_local.dart';

enum PerfilAcesso { cliente, administrador, vendedor }

class PerfilCliente {
  const PerfilCliente({
    required this.nome,
    required this.email,
    required this.telefone,
    required this.cpf,
    required this.cnh,
    required this.endereco,
  });

  final String nome;
  final String email;
  final String telefone;
  final String cpf;
  final String cnh;
  final String endereco;
}

class PerfilVendedor {
  const PerfilVendedor({
    required this.nome,
    required this.email,
    required this.telefone,
    required this.cargo,
    required this.vendasConcluidas,
    required this.producaoMensal,
  });

  final String nome;
  final String email;
  final String telefone;
  final String cargo;
  final int vendasConcluidas;
  final int producaoMensal;
}

enum StatusCadastroCliente { pendente, aprovado, recusado }

StatusCadastroCliente _statusDoJson(Object? valor) => switch (valor) {
  'aprovado' => StatusCadastroCliente.aprovado,
  'recusado' => StatusCadastroCliente.recusado,
  _ => StatusCadastroCliente.pendente,
};

String? _texto(Object? valor) =>
    valor is String && valor.isNotEmpty ? valor : null;

Map<String, Object?> cadastroJsonToJson(CadastroCliente cadastro) {
  return <String, Object?>{
    'id': cadastro.id,
    'nome': cadastro.nome,
    'email': cadastro.email,
    'cpf': cadastro.cpf,
    'documentoIdentidade': cadastro.documentoIdentidade,
    'dataNascimento': cadastro.dataNascimento,
    'telefone': cadastro.telefone,
    'contatoEmergencia': cadastro.contatoEmergencia,
    'telefoneEmergencia': cadastro.telefoneEmergencia,
    'cep': cadastro.cep,
    'endereco': cadastro.endereco,
    'numeroEndereco': cadastro.numeroEndereco,
    'complemento': cadastro.complemento,
    'cidade': cadastro.cidade,
    'estado': cadastro.estado,
    'numeroCnh': cadastro.numeroCnh,
    'categoriaCnh': cadastro.categoriaCnh,
    'validadeCnh': cadastro.validadeCnh,
    'status': cadastro.status.name,
    'fotoFrenteCnh': base64Encode(cadastro.fotoFrenteCnh),
    'fotoVersoCnh': base64Encode(cadastro.fotoVersoCnh),
    'fotoRosto': base64Encode(cadastro.fotoRosto),
  };
}

CadastroCliente cadastroJsonToModel(Map<String, dynamic> json) =>
    CadastroCliente(
      id: json['id'] as String,
      nome: json['nome'] as String,
      email: json['email'] as String,
      cpf: json['cpf'] as String,
      documentoIdentidade: json['documentoIdentidade'] as String? ?? '',
      dataNascimento: json['dataNascimento'] as String? ?? '',
      telefone: json['telefone'] as String? ?? '',
      contatoEmergencia: json['contatoEmergencia'] as String? ?? '',
      telefoneEmergencia: json['telefoneEmergencia'] as String? ?? '',
      cep: json['cep'] as String? ?? '',
      endereco: json['endereco'] as String? ?? '',
      numeroEndereco: json['numeroEndereco'] as String? ?? '',
      complemento: json['complemento'] as String? ?? '',
      cidade: json['cidade'] as String? ?? '',
      estado: json['estado'] as String? ?? '',
      numeroCnh: json['numeroCnh'] as String? ?? '',
      categoriaCnh: json['categoriaCnh'] as String? ?? 'A',
      validadeCnh: json['validadeCnh'] as String? ?? '',
      fotoFrenteCnh: _bytes(json['fotoFrenteCnh']),
      fotoVersoCnh: _bytes(json['fotoVersoCnh']),
      fotoRosto: _bytes(json['fotoRosto']),
      status: _statusDoJson(json['status']),
    );

Uint8List _bytes(Object? valor) {
  final base64 = valor is String ? base64Decode(valor) : <int>[];
  return base64.isEmpty ? Uint8List(0) : Uint8List.fromList(base64);
}

class CadastroCliente {
  const CadastroCliente({
    required this.id,
    required this.nome,
    required this.email,
    required this.cpf,
    required this.documentoIdentidade,
    required this.dataNascimento,
    required this.telefone,
    required this.contatoEmergencia,
    required this.telefoneEmergencia,
    required this.cep,
    required this.endereco,
    required this.numeroEndereco,
    required this.complemento,
    required this.cidade,
    required this.estado,
    required this.numeroCnh,
    required this.categoriaCnh,
    required this.validadeCnh,
    required this.fotoFrenteCnh,
    required this.fotoVersoCnh,
    required this.fotoRosto,
    this.status = StatusCadastroCliente.pendente,
  });

  final String id;
  final String nome;
  final String email;
  final String cpf;
  final String documentoIdentidade;
  final String dataNascimento;
  final String telefone;
  final String contatoEmergencia;
  final String telefoneEmergencia;
  final String cep;
  final String endereco;
  final String numeroEndereco;
  final String complemento;
  final String cidade;
  final String estado;
  final String numeroCnh;
  final String categoriaCnh;
  final String validadeCnh;
  final Uint8List fotoFrenteCnh;
  final Uint8List fotoVersoCnh;
  final Uint8List fotoRosto;
  final StatusCadastroCliente status;

  String get enderecoCompleto => [
    '$endereco, $numeroEndereco',
    if (complemento.trim().isNotEmpty) complemento,
    '$cidade - $estado',
    'CEP $cep',
  ].join(' • ');

  CadastroCliente comStatus(StatusCadastroCliente novoStatus) =>
      CadastroCliente(
        id: id,
        nome: nome,
        email: email,
        cpf: cpf,
        documentoIdentidade: documentoIdentidade,
        dataNascimento: dataNascimento,
        telefone: telefone,
        contatoEmergencia: contatoEmergencia,
        telefoneEmergencia: telefoneEmergencia,
        cep: cep,
        endereco: endereco,
        numeroEndereco: numeroEndereco,
        complemento: complemento,
        cidade: cidade,
        estado: estado,
        numeroCnh: numeroCnh,
        categoriaCnh: categoriaCnh,
        validadeCnh: validadeCnh,
        fotoFrenteCnh: fotoFrenteCnh,
        fotoVersoCnh: fotoVersoCnh,
        fotoRosto: fotoRosto,
        status: novoStatus,
      );
}

/// Serialização da frota customizada para o armazenamento local.
Map<String, Object?> motoToJson(moto_data.Moto moto) => <String, Object?>{
  'id': moto.id,
  'nome': moto.nome,
  'categoria': moto.categoria,
  'cilindrada': moto.cilindrada,
  'cambio': moto.cambio,
  'consumo': moto.consumo,
  'precoDia': moto.precoDia,
  'marca': moto.marca,
  'precoSemanal': moto.precoSemanal,
  'precoMensal': moto.precoMensal,
  'imagem': moto.imagem,
  'anoFabricacao': moto.anoFabricacao,
  'sincronizadaBanco': moto.sincronizadaBanco,
  'descricao': moto.descricao,
  'indicacao': moto.indicacao,
  'destaque': moto.destaque,
  'disponivelParaAluguel': moto.disponivelParaAluguel,
  'quantidadeTotal': moto.quantidadeTotal,
  'quantidadeDisponivel': moto.quantidadeDisponivel,
  'quantidadeReservada': moto.quantidadeReservada,
  'quantidadeLocada': moto.quantidadeLocada,
  'quantidadeManutencao': moto.quantidadeManutencao,
  'fotos': [for (final foto in moto.fotos) base64Encode(foto)],
};

Map<String, Object?> motoToAnuncioJson(moto_data.Moto moto) {
  return motoToJson(moto)
    ..remove('precoSemanal')
    ..remove('precoMensal')
    ..remove('sincronizadaBanco')
    ..remove('quantidadeTotal')
    ..remove('quantidadeDisponivel')
    ..remove('quantidadeReservada')
    ..remove('quantidadeLocada')
    ..remove('quantidadeManutencao');
}

moto_data.Moto motoFromJson(Map<String, dynamic> json) => moto_data.Moto(
  id: json['id'] as String,
  nome: json['nome'] as String,
  categoria: json['categoria'] as String? ?? 'Urbana',
  cilindrada: json['cilindrada'] as String? ?? '',
  cambio: json['cambio'] as String? ?? 'Manual',
  consumo: json['consumo'] as String? ?? '',
  precoDia: num.tryParse('${json['precoDia']}') ?? 0,
  marca: json['marca'] as String? ?? '',
  precoSemanal: (json['precoSemanal'] as num?)?.toInt() ?? 0,
  precoMensal: (json['precoMensal'] as num?)?.toInt() ?? 0,
  imagem: json['imagem'] as String? ?? 'assets/images/cg160.jpg',
  anoFabricacao: (json['anoFabricacao'] as num?)?.toInt() ?? 2025,
  // Toda entrada devolvida pelo endpoint de catálogo é persistida no banco.
  // Isso garante que edições feitas pelo painel sejam enviadas à API.
  sincronizadaBanco: true,
  descricao:
      json['descricao'] as String? ??
      'Motocicleta revisada, confortável e pronta para locação.',
  indicacao:
      json['indicacao'] as String? ??
      'Indicada para deslocamentos urbanos e uso diário.',
  destaque: _texto(json['destaque']),
  disponivelParaAluguel: json['disponivelParaAluguel'] == true,
  quantidadeTotal: (json['quantidadeTotal'] as num?)?.toInt(),
  quantidadeDisponivel: (json['quantidadeDisponivel'] as num?)?.toInt(),
  quantidadeReservada: (json['quantidadeReservada'] as num?)?.toInt(),
  quantidadeLocada: (json['quantidadeLocada'] as num?)?.toInt(),
  quantidadeManutencao: (json['quantidadeManutencao'] as num?)?.toInt(),
  fotos: (json['fotos'] as List<Object?>? ?? const [])
      .whereType<String>()
      .map((base64) => _bytes(base64))
      .toList(),
);

abstract class LocaJaRepository extends ChangeNotifier {
  List<moto_data.Moto> get motos;
  List<CadastroCliente> get cadastrosClientes;
  PerfilCliente get perfilCliente;
  PerfilVendedor get perfilVendedor;
  PerfilAcesso? get sessaoAtual;

  /// Carrega sessão, frota e cadastros persistidos. Segura em memória:
  /// nenhuma chamada de armazenamento é feita se `store` for omitida
  /// (caso dos testes).
  Future<void> carregarEstado();

  /// Indica se [carregarEstado] já terminou de restaurar o estado local.
  bool get estadoCarregado;

  /// Busca novamente os anúncios publicados. A mesma lista abastece o painel,
  /// a página inicial e o catálogo.
  Future<void> atualizarCatalogoMotos();

  void adicionarMoto(moto_data.Moto moto);
  void atualizarMoto(moto_data.Moto moto);
  void removerMoto(String id);
  void adicionarCadastroCliente(CadastroCliente cadastro);
  void atualizarStatusCadastroCliente(String id, StatusCadastroCliente status);
  void iniciarSessao(PerfilAcesso perfil, String email);
  void encerrarSessao();
}

const _chaveSessao = 'sessao';
const _chaveCadastros = 'cadastros_clientes';
const _chaveMotosPersonalizadas = 'motos_personalizadas';
const _chaveMotosCatalogoEditadas = 'motos_catalogo_editadas';
const _chaveMotosCatalogoRemovidas = 'motos_catalogo_removidas';

class LocalDemoRepository extends LocaJaRepository {
  LocalDemoRepository({LocalStore? store, AuthApi? anunciosApi})
    : _store = store,
      _anunciosApi = anunciosApi ?? authApi;

  final LocalStore? _store;
  final AuthApi _anunciosApi;

  final List<moto_data.Moto> _motosPersonalizadas = [];
  final Map<String, moto_data.Moto> _motosCatalogoEditadas = {};
  final Set<String> _motosCatalogoRemovidas = {};
  final Map<String, moto_data.Moto?> _motosCatalogoRemoto = {};
  final List<CadastroCliente> _cadastrosClientes = [];
  PerfilAcesso? _sessaoAtual;
  String _emailCliente = 'mariana@email.com';
  String _emailVendedor = 'carlos.mendes@locaja.com';
  bool _estadoCarregado = false;

  @override
  Future<void> carregarEstado() async {
    if (_estadoCarregado) return;
    final store = _store;
    if (store != null) {
      final bruto = await Future.wait([
        store.get(_chaveSessao),
        store.get(_chaveCadastros),
        store.get(_chaveMotosPersonalizadas),
        store.get(_chaveMotosCatalogoEditadas),
        store.get(_chaveMotosCatalogoRemovidas),
      ]);
      final sessao = bruto[0];
      final cadastrosBruto = bruto[1];
      final personalizadasBruto = bruto[2];
      final editadasBruto = bruto[3];
      final removidasBruto = bruto[4];

      if (sessao != null) {
        final lista = jsonDecode(sessao);
        if (lista is List &&
            lista.length == 2 &&
            (lista[0] == 'cliente' || lista[0] == 'administrador')) {
          _sessaoAtual = lista[0] == 'cliente'
              ? PerfilAcesso.cliente
              : PerfilAcesso.administrador;
          if (lista[1] is String && (lista[1] as String).isNotEmpty) {
            if (_sessaoAtual == PerfilAcesso.cliente) {
              _emailCliente = lista[1] as String;
            } else {
              _emailVendedor = lista[1] as String;
            }
          }
        }
      }

      _lerLista<CadastroCliente>(
        cadastrosBruto,
        (item) => item is Map
            ? cadastroJsonToModel(Map<String, dynamic>.from(item))
            : null,
        (cadastro) => _cadastrosClientes.add(cadastro),
      );

      final personalizadas = <moto_data.Moto>[];
      _lerLista<moto_data.Moto>(
        personalizadasBruto,
        (item) =>
            item is Map ? motoFromJson(Map<String, dynamic>.from(item)) : null,
        (moto) => personalizadas.add(moto),
      );
      _motosPersonalizadas
        ..clear()
        ..addAll(personalizadas);

      _lerLista<moto_data.Moto>(
        editadasBruto,
        (item) =>
            item is Map ? motoFromJson(Map<String, dynamic>.from(item)) : null,
        (moto) => _motosCatalogoEditadas[moto.id] = moto,
      );

      if (removidasBruto != null) {
        final ids = jsonDecode(removidasBruto);
        if (ids is List) {
          for (final id in ids.whereType<String>()) {
            _motosCatalogoRemovidas.add(id);
          }
        }
      }
    }
    if (store != null) await _carregarCatalogoRemoto();
    _estadoCarregado = true;
    notifyListeners();
  }

  Future<void> _carregarCatalogoRemoto() async {
    try {
      final anuncios = await _anunciosApi.listarAnunciosMotos();
      final catalogoRemoto = <String, moto_data.Moto?>{};
      for (final anuncio in anuncios) {
        final id = anuncio['id'];
        if (id is! String) continue;
        catalogoRemoto[id] = anuncio['ativo'] == false
            ? null
            : motoFromJson(anuncio);
      }
      // A resposta completa da API é a fonte de verdade: assim uma alteração
      // feita no painel aparece igualmente em todas as páginas do site.
      _motosCatalogoRemoto
        ..clear()
        ..addAll(catalogoRemoto);
    } on AuthApiException {
      // O catálogo local continua disponível quando a API está indisponível.
    }
  }

  @override
  Future<void> atualizarCatalogoMotos() async {
    await _carregarCatalogoRemoto();
    notifyListeners();
  }

  void _lerLista<T>(
    String? valor,
    T? Function(Object?) converter,
    void Function(T item) registrar,
  ) {
    if (valor == null) return;
    final lista = jsonDecode(valor);
    if (lista is! List) return;
    for (final item in lista) {
      final convertido = converter(item);
      if (convertido != null) registrar(convertido);
    }
  }

  @override
  bool get estadoCarregado => _estadoCarregado;

  @override
  List<moto_data.Moto> get motos {
    // Enquanto a API não responde, preservamos os anúncios locais. Quando ela
    // responde, o catálogo remoto passa a prevalecer para evitar que uma cópia
    // antiga esconda uma atualização publicada por um administrador.
    final resultado = <moto_data.Moto>[
      for (final moto in _motosPersonalizadas)
        if (!_motosCatalogoRemoto.containsKey(moto.id)) moto,
    ];
    for (final catalogo in moto_data.motos) {
      if (_motosCatalogoRemoto.containsKey(catalogo.id)) {
        final remoto = _motosCatalogoRemoto[catalogo.id];
        if (remoto != null) resultado.add(remoto);
        continue;
      }
      if (_motosCatalogoRemovidas.contains(catalogo.id)) continue;
      final editada = _motosCatalogoEditadas[catalogo.id];
      if (editada != null) {
        resultado.add(editada);
      } else {
        resultado.add(catalogo);
      }
    }
    for (final entry in _motosCatalogoRemoto.entries) {
      if (entry.value != null &&
          !moto_data.motos.any((moto) => moto.id == entry.key)) {
        resultado.add(entry.value!);
      }
    }
    return List.unmodifiable(resultado);
  }

  @override
  List<CadastroCliente> get cadastrosClientes =>
      List.unmodifiable(_cadastrosClientes);

  @override
  PerfilAcesso? get sessaoAtual => _sessaoAtual;

  @override
  PerfilCliente get perfilCliente => PerfilCliente(
    nome: 'Mariana Oliveira',
    email: _emailCliente,
    telefone: '(11) 99999-1234',
    cpf: '***.456.789-**',
    cnh: 'Categoria A • válida até 2028',
    endereco: 'São Paulo, SP',
  );

  @override
  PerfilVendedor get perfilVendedor => PerfilVendedor(
    nome: 'Carlos Mendes',
    email: _emailVendedor,
    telefone: '(11) 3333-0101',
    cargo: 'Consultor de vendas',
    vendasConcluidas: 28,
    producaoMensal: 12,
  );

  @override
  void adicionarMoto(moto_data.Moto moto) {
    if (_motosCatalogoRemoto.containsKey(moto.id)) {
      _motosCatalogoRemoto[moto.id] = moto;
    } else {
      _motosPersonalizadas.insert(0, moto);
    }
    _persistirMotos();
    notifyListeners();
  }

  @override
  void atualizarMoto(moto_data.Moto moto) {
    final indexPersonalizada = _motosPersonalizadas.indexWhere(
      (item) => item.id == moto.id,
    );
    if (indexPersonalizada >= 0) {
      _motosPersonalizadas[indexPersonalizada] = moto;
    } else if (_motosCatalogoRemoto.containsKey(moto.id)) {
      // Também cobre anúncios criados no painel que ainda não existem no
      // catálogo fixo do aplicativo.
      _motosCatalogoRemoto[moto.id] = moto;
    } else if (moto_data.motos.any((item) => item.id == moto.id)) {
      _motosCatalogoEditadas[moto.id] = moto;
    } else {
      throw StateError('Moto ${moto.id} não encontrada para atualização.');
    }
    _persistirMotos();
    notifyListeners();
  }

  @override
  void removerMoto(String id) {
    final indexPersonalizada = _motosPersonalizadas.indexWhere(
      (item) => item.id == id,
    );
    if (indexPersonalizada >= 0) {
      _motosPersonalizadas.removeAt(indexPersonalizada);
      _persistirMotos();
      notifyListeners();
      return;
    }
    if (_motosCatalogoRemoto.containsKey(id)) {
      _motosCatalogoRemoto[id] = null;
      _motosCatalogoEditadas.remove(id);
      if (moto_data.motos.any((item) => item.id == id)) {
        _motosCatalogoRemovidas.add(id);
      }
      _persistirMotos();
      notifyListeners();
      return;
    }
    _motosCatalogoEditadas.remove(id);
    if (!moto_data.motos.any((item) => item.id == id)) {
      throw StateError('Moto $id não encontrada para exclusão.');
    }
    _motosCatalogoRemovidas.add(id);
    _persistirMotos();
    notifyListeners();
  }

  @override
  void adicionarCadastroCliente(CadastroCliente cadastro) {
    if (_cadastrosClientes.any((item) => item.id == cadastro.id)) {
      throw StateError('Cadastro ${cadastro.id} já existe.');
    }
    _cadastrosClientes.insert(0, cadastro);
    _persistirCadastros();
    notifyListeners();
  }

  @override
  void atualizarStatusCadastroCliente(String id, StatusCadastroCliente status) {
    final index = _cadastrosClientes.indexWhere((item) => item.id == id);
    if (index < 0) {
      throw StateError('Cadastro $id não encontrado para atualização.');
    }
    _cadastrosClientes[index] = _cadastrosClientes[index].comStatus(status);
    _persistirCadastros();
    notifyListeners();
  }

  @override
  void iniciarSessao(PerfilAcesso perfil, String email) {
    _sessaoAtual = perfil;
    if (perfil == PerfilAcesso.cliente) {
      _emailCliente = email;
    } else {
      _emailVendedor = email;
    }
    _persistirSessao();
    notifyListeners();
  }

  @override
  void encerrarSessao() {
    _sessaoAtual = null;
    _persistirSessao();
    notifyListeners();
  }

  Future<void> _persistirSessao() async {
    final store = _store;
    if (store == null) return;
    final perfil = _sessaoAtual;
    if (perfil == null) {
      await store.remove(_chaveSessao);
      return;
    }
    final email = perfil == PerfilAcesso.cliente
        ? _emailCliente
        : _emailVendedor;
    await store.set(_chaveSessao, jsonEncode([perfil.name, email]));
  }

  Future<void> _persistirCadastros() async {
    final store = _store;
    if (store == null) return;
    await store.set(
      _chaveCadastros,
      jsonEncode([
        for (final item in _cadastrosClientes) cadastroJsonToJson(item),
      ]),
    );
  }

  Future<void> _persistirMotos() async {
    final store = _store;
    if (store == null) return;
    await Future.wait([
      store.set(
        _chaveMotosPersonalizadas,
        jsonEncode([for (final item in _motosPersonalizadas) motoToJson(item)]),
      ),
      store.set(
        _chaveMotosCatalogoEditadas,
        jsonEncode([
          for (final entry in _motosCatalogoEditadas.entries)
            motoToJson(entry.value),
        ]),
      ),
      store.set(
        _chaveMotosCatalogoRemovidas,
        jsonEncode(_motosCatalogoRemovidas.toList()),
      ),
    ]);
  }
}

final LocaJaRepository appRepository = LocalDemoRepository(
  store: kIsWeb ? const WebLocalStore() : _StoreFromPreferences(),
);

/// Adiciona `shared_preferences` de forma preguiçosa e reutilizável,
/// para que `appRepository` possa ser criado sem acesso assíncrono ao
/// construtor e os testes continuem usando o repositório em memória.
class _StoreFromPreferences implements LocalStore {
  SharedPreferences? _prefs;

  Future<SharedPreferences> _garantir() async =>
      _prefs ??= await SharedPreferences.getInstance();

  @override
  Future<void> set(String key, String? value) async {
    final prefs = await _garantir();
    await PreferencesLocalStore(prefs).set(key, value);
  }

  @override
  Future<String?> get(String key) async => (await _garantir()).getString(key);

  @override
  Future<void> remove(String key) async {
    final prefs = await _garantir();
    await PreferencesLocalStore(prefs).remove(key);
  }
}
