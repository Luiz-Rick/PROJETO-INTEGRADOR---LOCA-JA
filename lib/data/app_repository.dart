import 'package:flutter/foundation.dart';

import 'motos.dart' as moto_data;

enum PerfilAcesso { cliente, administrador }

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

abstract class LocaJaRepository extends ChangeNotifier {
  List<moto_data.Moto> get motos;
  List<CadastroCliente> get cadastrosClientes;
  PerfilCliente get perfilCliente;
  PerfilVendedor get perfilVendedor;
  PerfilAcesso? get sessaoAtual;

  void adicionarMoto(moto_data.Moto moto);
  void atualizarMoto(moto_data.Moto moto);
  void adicionarCadastroCliente(CadastroCliente cadastro);
  void atualizarStatusCadastroCliente(
    String id,
    StatusCadastroCliente status,
  );
  void iniciarSessao(PerfilAcesso perfil, String email);
  void encerrarSessao();
}

class LocalDemoRepository extends LocaJaRepository {
  final List<moto_data.Moto> _motos = List.of(moto_data.motos);
  final List<CadastroCliente> _cadastrosClientes = [];
  PerfilAcesso? _sessaoAtual;
  String _emailCliente = 'mariana@email.com';
  String _emailVendedor = 'carlos.mendes@locaja.com';

  @override
  List<moto_data.Moto> get motos => List.unmodifiable(_motos);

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
    cnh: 'Categoria A • valida ate 2028',
    endereco: 'Sao Paulo, SP',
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
    _motos.insert(0, moto);
    notifyListeners();
  }

  @override
  void atualizarMoto(moto_data.Moto moto) {
    final index = _motos.indexWhere((item) => item.id == moto.id);
    if (index < 0) {
      throw StateError('Moto ${moto.id} nao encontrada para atualizacao.');
    }
    _motos[index] = moto;
    notifyListeners();
  }

  @override
  void adicionarCadastroCliente(CadastroCliente cadastro) {
    if (_cadastrosClientes.any((item) => item.id == cadastro.id)) {
      throw StateError('Cadastro ${cadastro.id} ja existe.');
    }
    _cadastrosClientes.insert(0, cadastro);
    notifyListeners();
  }

  @override
  void atualizarStatusCadastroCliente(
    String id,
    StatusCadastroCliente status,
  ) {
    final index = _cadastrosClientes.indexWhere((item) => item.id == id);
    if (index < 0) {
      throw StateError('Cadastro $id nao encontrado para atualizacao.');
    }
    _cadastrosClientes[index] = _cadastrosClientes[index].comStatus(status);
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
    notifyListeners();
  }

  @override
  void encerrarSessao() {
    _sessaoAtual = null;
    notifyListeners();
  }
}

final LocaJaRepository appRepository = LocalDemoRepository();
