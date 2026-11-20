/// Validação de documentos numéricos com dígito verificador e de datas no
/// formato brasileiro (dd/mm/aaaa).
library;

import 'package:flutter/services.dart';

String _somenteDigitos(String valor) => valor.replaceAll(RegExp(r'[^0-9]'), '');

class CpfInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = _somenteDigitos(newValue.text);
    final value = digits.length > 11 ? digits.substring(0, 11) : digits;
    final formatted = value.length <= 3
        ? value
        : value.length <= 6
        ? '${value.substring(0, 3)}.${value.substring(3)}'
        : value.length <= 9
        ? '${value.substring(0, 3)}.${value.substring(3, 6)}.${value.substring(6)}'
        : '${value.substring(0, 3)}.${value.substring(3, 6)}.${value.substring(6, 9)}-${value.substring(9)}';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Valida um CPF: 11 dígitos, não pode ter todos iguais e os dois dígitos
/// verificadores precisam conferir com o algoritmo oficial.
String? validarCpf(String? valor) {
  final cpf = _somenteDigitos(valor ?? '');
  if (cpf.length != 11) return 'O CPF deve ter 11 dígitos.';
  if (RegExp(r'^(.)\1{10}$').hasMatch(cpf)) {
    return 'CPF inválido: não é possível ter todos os dígitos iguais.';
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
    return 'CPF inválido. Verifique os dígitos.';
  }
  return null;
}

/// Valida o número de registro da CNH: 11 dígitos (9 de base + 2 verificadores),
/// módulo 11 com pesos oficiais: 9..1 no primeiro dígito e 1..9 no segundo, com
/// o desconto de 2 no segundo cálculo quando o primeiro dígito "estoura" (resto
/// 10 ou mais).
String? validarCnh(String? valor) {
  final cnh = _somenteDigitos(valor ?? '');
  if (cnh.length != 11) return 'A CNH deve ter 11 dígitos.';
  if (RegExp(r'^(.)\1{10}$').hasMatch(cnh)) {
    return 'CNH inválida: não é possível ter todos os dígitos iguais.';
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
    return 'CNH inválida. Verifique os dígitos.';
  }
  final segundoOk =
      cnh[10] == dv2.toString() ||
      (dv2SemDescontoModulado >= 0 &&
          cnh[10] == dv2SemDescontoModulado.toString());
  if (!segundoOk) return 'CNH inválida. Verifique os dígitos.';
  return null;
}

/// Interpreta uma data no formato dd/mm/aaaa; retorna null se o texto ou o
/// dia/mês/ano não existir no calendário.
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
