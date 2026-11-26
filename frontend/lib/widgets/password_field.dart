import 'package:flutter/material.dart';

/// Campo de senha padronizado com controle de visibilidade acessível.
class PasswordTextField extends StatefulWidget {
  const PasswordTextField({
    super.key,
    this.controller,
    this.decoration = const InputDecoration(),
    this.autofocus = false,
    this.enabled = true,
    this.enableSuggestions = false,
    this.autocorrect = false,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final InputDecoration decoration;
  final bool autofocus;
  final bool enabled;
  final bool enableSuggestions;
  final bool autocorrect;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  var _visible = false;

  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.controller,
    autofocus: widget.autofocus,
    enabled: widget.enabled,
    enableSuggestions: widget.enableSuggestions,
    autocorrect: widget.autocorrect,
    textInputAction: widget.textInputAction,
    obscureText: !_visible,
    onSubmitted: widget.onSubmitted,
    decoration: widget.decoration.copyWith(
      suffixIcon: IconButton(
        tooltip: _visible ? 'Ocultar senha' : 'Mostrar senha',
        icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
        onPressed: () => setState(() => _visible = !_visible),
      ),
    ),
  );
}

class PasswordFormField extends StatefulWidget {
  const PasswordFormField({
    super.key,
    this.controller,
    this.decoration = const InputDecoration(),
    this.autofocus = false,
    this.enabled = true,
    this.textInputAction,
    this.onFieldSubmitted,
    this.validator,
  });

  final TextEditingController? controller;
  final InputDecoration decoration;
  final bool autofocus;
  final bool enabled;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldValidator<String>? validator;

  @override
  State<PasswordFormField> createState() => _PasswordFormFieldState();
}

class _PasswordFormFieldState extends State<PasswordFormField> {
  var _visible = false;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    autofocus: widget.autofocus,
    enabled: widget.enabled,
    textInputAction: widget.textInputAction,
    obscureText: !_visible,
    onFieldSubmitted: widget.onFieldSubmitted,
    validator: widget.validator,
    decoration: widget.decoration.copyWith(
      suffixIcon: IconButton(
        tooltip: _visible ? 'Ocultar senha' : 'Mostrar senha',
        icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
        onPressed: () => setState(() => _visible = !_visible),
      ),
    ),
  );
}
