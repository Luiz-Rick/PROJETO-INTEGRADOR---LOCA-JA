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

abstract class LocaJaRepository extends ChangeNotifier {
  List<moto_data.Moto> get motos;
  PerfilCliente get perfilCliente;
  PerfilVendedor get perfilVendedor;
  PerfilAcesso? get sessaoAtual;

  void adicionarMoto(moto_data.Moto moto);
  void iniciarSessao(PerfilAcesso perfil, String email);
  void encerrarSessao();
}

class LocalDemoRepository extends LocaJaRepository {
  final List<moto_data.Moto> _motos = List.of(moto_data.motos);
  PerfilAcesso? _sessaoAtual;
  String _emailCliente = 'mariana@email.com';
  String _emailVendedor = 'carlos.mendes@locaja.com';

  @override
  List<moto_data.Moto> get motos => List.unmodifiable(_motos);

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
