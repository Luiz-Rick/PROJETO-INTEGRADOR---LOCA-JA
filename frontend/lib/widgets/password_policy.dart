bool senhaForte(String value) {
  return value.length >= 8 &&
      RegExp(r'[A-Z]').hasMatch(value) &&
      RegExp(r'[a-z]').hasMatch(value) &&
      RegExp(r'\d').hasMatch(value) &&
      RegExp(r'[^A-Za-z0-9]').hasMatch(value);
}

const mensagemSenhaForte =
    'Use ao menos 8 caracteres, com maiúscula, minúscula, número e símbolo.';
