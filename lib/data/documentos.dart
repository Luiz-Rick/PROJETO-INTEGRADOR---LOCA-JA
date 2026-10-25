/// Validacao de documentos numericos com digito verificador e de datas no
/// formato brasileiro (dd/mm/aaaa).
library;

String _somenteDigitos(String valor) => valor.replaceAll(RegExp(r'[^0-9]'), '');

/// Valida um CPF: 11 digitos, nao pode ter todos iguais e os dois digitos
/// verificadores precisam conferir com o algoritmo oficial.
String? validarCpf(String? valor) {
  final cpf = _somenteDigitos(valor ?? '');
  if (cpf.length != 11) return 'O CPF deve ter 11 digitos.';
  if (RegExp(r'^(.)\1{10}$').hasMatch(cpf)) {
    return 'CPF invalido: nao e possivel ter todos os digitos iguais.';
  }

  int digito(String base) {
    var soma = 0;
    for (var i = 0; i < base.length; i++) {
      soma += int.parse(base[i]) * (base.length + 1 - i);
    }
    final resto = (soma * 10) % 11;
    return resto == 10 ? 0 : resto;
  }

  final esperado =
      '${digito(cpf.substring(0, 9))}'
      '${digito('${cpf.substring(0, 9)}${digito(cpf.substring(0, 9))}')}';
  if (cpf.substring(9) != esperado) {
    return 'CPF invalido. Verifique os digitos.';
  }
  return null;
}

/// Valida o numero de registro da CNH: 11 digitos (9 de base + 2 verificadores),
/// modulo 11 com pesos oficiais: 9..1 no primeiro dígito e 1..9 no segundo, com
/// o desconto de 2 no segundo cálculo quando o primeiro dígito "estoura" (resto
/// 10 ou mais).
String? validarCnh(String? valor) {
  final cnh = _somenteDigitos(valor ?? '');
  if (cnh.length != 11) return 'A CNH deve ter 11 digitos.';
  if (RegExp(r'^(.)\1{10}$').hasMatch(cnh)) {
    return 'CNH invalida: nao e possivel ter todos os digitos iguais.';
  }

  const pesosPrimeiro = [9, 8, 7, 6, 5, 4, 3, 2, 1];
  var soma = 0;
  for (var i = 0; i < 9; i++) {
    soma += int.parse(cnh[i]) * pesosPrimeiro[i];
  }
  var dv1 = soma % 11;
  var desconto = 0;
  if (dv1 >= 10) {
    dv1 = 0;
    desconto = 2;
  }

  const pesosSegundo = [1, 2, 3, 4, 5, 6, 7, 8, 9];
  soma = 0;
  for (var i = 0; i < 9; i++) {
    soma += int.parse(cnh[i]) * pesosSegundo[i];
  }
  final resto = soma % 11;
  var dv2 = resto - desconto;
  if (dv2 < 0) dv2 += 11;
  if (dv2 >= 10) dv2 = 0;
  final dv2SemDescontoModulado = resto - desconto;

  if (cnh[9] != dv1.toString()) {
    return 'CNH invalida. Verifique os digitos.';
  }
  final segundoOk = cnh[10] == dv2.toString() ||
      (dv2SemDescontoModulado >= 0 && cnh[10] == dv2SemDescontoModulado.toString());
  if (!segundoOk) return 'CNH invalida. Verifique os digitos.';
  return null;
}

/// Interpreta uma data no formato dd/mm/aaaa; retorna null se o texto ou o
/// dia/mes/ano nao existir no calendario.
DateTime? dataBrasileira(String? valor) {
  final bruto = (valor ?? '').trim();
  final match = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(bruto);
  if (match == null) return null;
  final dia = int.parse(match.group(1)!);
  final mes = int.parse(match.group(2)!);
  final ano = int.parse(match.group(3)!);
  if (ano < 1900 || ano > 2100) return null;
  final candidata = DateTime(ano, mes, dia);
  if (candidata.day != dia || candidata.month != mes) return null;
  return candidata;
}
