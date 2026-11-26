import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../data/api_autenticacao.dart';
import '../data/repositorio_aplicacao.dart';
import '../data/documentos.dart' as documentos;
import '../theme/app_theme.dart';
import '../widgets/date_input_formatter.dart';
import '../widgets/password_field.dart';

const _cidadesPorUf = <String, List<String>>{
  'AC': ['Rio Branco'],
  'AL': ['Maceió'],
  'AP': ['Macapá'],
  'AM': ['Manaus'],
  'BA': ['Salvador'],
  'CE': ['Fortaleza'],
  'DF': ['Brasília'],
  'ES': ['Vitória'],
  'GO': ['Goiânia'],
  'MA': ['São Luís'],
  'MT': ['Cuiabá'],
  'MS': ['Campo Grande'],
  'MG': ['Belo Horizonte'],
  'PA': ['Belém'],
  'PB': ['João Pessoa'],
  'PR': ['Curitiba'],
  'PE': ['Recife'],
  'PI': ['Teresina'],
  'RJ': ['Rio de Janeiro'],
  'RN': ['Natal'],
  'RS': ['Porto Alegre'],
  'RO': ['Porto Velho'],
  'RR': ['Boa Vista'],
  'SC': ['Florianópolis'],
  'SP': ['São Paulo'],
  'SE': ['Aracaju'],
  'TO': ['Palmas'],
};
const _ufs = <String>[
  'AC',
  'AL',
  'AP',
  'AM',
  'BA',
  'CE',
  'DF',
  'ES',
  'GO',
  'MA',
  'MT',
  'MS',
  'MG',
  'PA',
  'PB',
  'PR',
  'PE',
  'PI',
  'RJ',
  'RN',
  'RS',
  'RO',
  'RR',
  'SC',
  'SP',
  'SE',
  'TO',
];

class EntrarPage extends StatefulWidget {
  const EntrarPage({
    super.key,
    required this.repository,
    required this.onLogin,
    this.authApi,
  });

  final LocaJaRepository repository;
  final void Function(PerfilAcesso perfil, String email) onLogin;
  final AuthApi? authApi;

  @override
  State<EntrarPage> createState() => _EntrarPageState();
}

class _EntrarPageState extends State<EntrarPage> {
  var _perfilSelecionado = PerfilAcesso.cliente;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: DefaultTabController(
                length: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Acesse sua conta',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Escolha o tipo de acesso para continuar.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 20),
                    SegmentedButton<PerfilAcesso>(
                      segments: const [
                        ButtonSegment(
                          value: PerfilAcesso.cliente,
                          icon: Icon(Icons.person_outline),
                          label: Text('Cliente'),
                        ),
                        ButtonSegment(
                          value: PerfilAcesso.administrador,
                          icon: Icon(Icons.admin_panel_settings_outlined),
                          label: Text('Administrador'),
                        ),
                        ButtonSegment(
                          value: PerfilAcesso.vendedor,
                          icon: Icon(Icons.storefront_outlined),
                          label: Text('Vendedor'),
                        ),
                      ],
                      selected: {_perfilSelecionado},
                      onSelectionChanged: (selection) =>
                          setState(() => _perfilSelecionado = selection.first),
                    ),
                    const SizedBox(height: 20),
                    const TabBar(
                      tabs: [
                        Tab(text: 'Entrar'),
                        Tab(text: 'Criar conta'),
                      ],
                    ),
                    SizedBox(
                      height: 390,
                      child: TabBarView(
                        children: [
                          _LoginForm(
                            perfil: _perfilSelecionado,
                            onSubmit: widget.onLogin,
                            authApi: widget.authApi ?? authApi,
                          ),
                          if (_perfilSelecionado == PerfilAcesso.cliente)
                            _RegistrationDetailsPage(
                              repository: widget.repository,
                            )
                          else
                            const Center(
                              child: Text(
                                'Contas da equipe são cadastradas por administradores. O cadastro público é exclusivo para clientes.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({
    required this.perfil,
    required this.onSubmit,
    required this.authApi,
  });

  final PerfilAcesso perfil;
  final void Function(PerfilAcesso perfil, String email) onSubmit;
  final AuthApi authApi;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  var _enviando = false;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _abrirRecuperacaoSenha() async {
    await showDialog<void>(
      context: context,
      builder: (context) => _RecuperacaoSenhaDialog(
        authApi: widget.authApi,
        initialEmail: _email.text.trim(),
      ),
    );
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _senha.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe seu e-mail e sua senha.')),
      );
      return;
    }
    setState(() => _enviando = true);
    try {
      final usuario = await widget.authApi.login(
        email: _email.text.trim(),
        senha: _senha.text,
      );
      if (!mounted) return;
      final perfil = usuario.tipo == TipoUsuario.cliente
          ? PerfilAcesso.cliente
          : usuario.perfilFuncionario == PerfilFuncionario.administrador
          ? PerfilAcesso.administrador
          : PerfilAcesso.vendedor;
      if (perfil != widget.perfil) {
        widget.authApi.encerrarSessao();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Esta conta pertence ao perfil ${perfil.name}. Selecione esse perfil para entrar.',
            ),
          ),
        );
        return;
      }
      widget.onSubmit(perfil, usuario.email);
    } on AuthApiException catch (erro) {
      if (!mounted) return;
      if (widget.perfil == PerfilAcesso.cliente &&
          _email.text.trim().toLowerCase() == 'luizhluiz0246@gmail.com' &&
          erro.message == 'E-mail ou senha inválidos.') {
        setState(() => _enviando = false);
        await _abrirRecuperacaoSenha();
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(erro.message)));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 18),
      children: [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: switch (widget.perfil) {
              PerfilAcesso.cliente => 'E-mail do cliente',
              PerfilAcesso.administrador => 'E-mail do administrador',
              PerfilAcesso.vendedor => 'E-mail do vendedor',
            },
            prefixIcon: Icon(Icons.mail_outline),
            hintText: 'email@exemplo.com',
          ),
        ),
        const SizedBox(height: 12),
        PasswordTextField(
          controller: _senha,
          decoration: InputDecoration(
            labelText: 'Senha',
            prefixIcon: Icon(Icons.lock_outline),
            hintText: '********',
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _enviando ? null : _abrirRecuperacaoSenha,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size(0, 48),
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            child: const Text(
              'Esqueci minha senha?',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _enviando ? null : _submit,
          icon: _enviando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.login),
          label: Text(switch (widget.perfil) {
            PerfilAcesso.cliente => 'Entrar como cliente',
            PerfilAcesso.administrador => 'Entrar como administrador',
            PerfilAcesso.vendedor => 'Entrar como vendedor',
          }),
        ),
      ],
    );
  }
}

class _RecuperacaoSenhaDialog extends StatefulWidget {
  const _RecuperacaoSenhaDialog({
    required this.authApi,
    this.initialEmail = '',
  });

  final AuthApi authApi;
  final String initialEmail;

  @override
  State<_RecuperacaoSenhaDialog> createState() =>
      _RecuperacaoSenhaDialogState();
}

class _RecuperacaoSenhaDialogState extends State<_RecuperacaoSenhaDialog> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _codigo = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacaoSenha = TextEditingController();
  var _enviando = false;
  var _erro = '';
  var _codigoEnviado = false;
  var _tokenValidado = false;
  var _senhaRedefinida = false;

  @override
  void initState() {
    super.initState();
    _email.text = widget.initialEmail;
  }

  @override
  void dispose() {
    _email.dispose();
    _codigo.dispose();
    _senha.dispose();
    _confirmacaoSenha.dispose();
    super.dispose();
  }

  Future<void> _enviarRecuperacao() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enviando = true;
      _erro = '';
    });

    try {
      await widget.authApi.solicitarRecuperacaoSenha(email: _email.text.trim());
      if (!mounted) return;
      setState(() => _codigoEnviado = true);
    } on AuthApiException catch (erro) {
      if (!mounted) return;
      setState(() => _erro = erro.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () =>
            _erro = 'Não foi possível concluir a solicitação. Tente novamente.',
      );
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Future<void> _redefinirSenha() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enviando = true;
      _erro = '';
    });

    try {
      await widget.authApi.confirmarRecuperacaoSenha(
        email: _email.text.trim(),
        token: _codigo.text.trim(),
        novaSenha: _senha.text,
      );
      if (!mounted) return;
      setState(() => _senhaRedefinida = true);
    } on AuthApiException catch (erro) {
      if (!mounted) return;
      setState(() => _erro = erro.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () =>
            _erro = 'Não foi possível concluir a solicitação. Tente novamente.',
      );
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  Future<void> _validarToken() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enviando = true;
      _erro = '';
    });

    try {
      await widget.authApi.validarRecuperacaoSenha(
        email: _email.text.trim(),
        token: _codigo.text.trim(),
      );
      if (!mounted) return;
      setState(() => _tokenValidado = true);
    } on AuthApiException catch (erro) {
      if (!mounted) return;
      setState(() => _erro = erro.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _erro = 'Não foi possível validar o token. Tente novamente.',
      );
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final concluido = _senhaRedefinida;
    final title = concluido
        ? 'Senha atualizada'
        : _tokenValidado
        ? 'Cadastrar nova senha'
        : _codigoEnviado
        ? 'Validar recuperação'
        : 'Recuperar senha';

    final primary = AppColors.accent;

    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      backgroundColor: const Color(0xFFDDE2DE),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          child: concluido
              ? SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Sua senha foi atualizada. Você já pode entrar com a nova senha.',
                      ),
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Voltar para login'),
                        ),
                      ),
                    ],
                  ),
                )
              : Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AppColors.ink,
                            ),
                      ),
                      const SizedBox(height: 12),
                      if (!_codigoEnviado) ...[
                        const Text(
                          'Informe o e-mail utilizado no cadastro para receber as instruções de recuperação.',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _email,
                          autofocus: true,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: _enviando
                              ? null
                              : (_) => _enviarRecuperacao(),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            hintText: 'locaja.alguemlotos@gmail.com',
                            prefixIcon: const Icon(
                              Icons.mail_outline,
                              color: AppColors.muted,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 1.4,
                              ),
                            ),
                          ),
                          validator: (valor) {
                            final email = valor?.trim() ?? '';
                            if (email.isEmpty) return 'Informe seu e-mail.';
                            if (!RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(email)) {
                              return 'Informe um e-mail válido.';
                            }
                            return null;
                          },
                        ),
                      ] else ...[
                        if (!_tokenValidado) ...[
                          if (_codigoEnviado) ...[
                            const Text(
                              'Um código foi enviado para o seu e-mail.',
                              style: TextStyle(
                                color: Color(0xFF176B3A),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          const Text(
                            'Se o e-mail estiver cadastrado, você receberá um código de 6 dígitos. Informe-o abaixo para continuar.',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextFormField(
                            controller: _codigo,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            textCapitalization: TextCapitalization.none,
                            autocorrect: false,
                            enableSuggestions: false,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: const Icon(
                                Icons.key_outlined,
                                color: AppColors.muted,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.4,
                                ),
                              ),
                            ),
                            validator: (valor) =>
                                RegExp(
                                  r'^[0-9]{6}$',
                                ).hasMatch(valor?.trim() ?? '')
                                ? null
                                : 'Informe o código de 6 dígitos recebido por e-mail.',
                          ),
                        ] else ...[
                          const Text(
                            'Crie uma nova senha com ao menos 8 caracteres.',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 18),
                          PasswordFormField(
                            controller: _senha,
                            autofocus: true,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                color: AppColors.muted,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.4,
                                ),
                              ),
                            ),
                            validator: (valor) => (valor?.length ?? 0) >= 8
                                ? null
                                : 'A senha deve ter ao menos 8 caracteres.',
                          ),
                          const SizedBox(height: 12),
                          PasswordFormField(
                            controller: _confirmacaoSenha,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: _enviando
                                ? null
                                : (_) => _redefinirSenha(),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white,
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                color: AppColors.muted,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.4,
                                ),
                              ),
                            ),
                            validator: (valor) => valor == _senha.text
                                ? null
                                : 'As senhas não conferem.',
                          ),
                        ],
                      ],
                      if (_erro.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          _erro,
                          style: const TextStyle(
                            color: Color(0xFFB71C1C),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: _enviando
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: const Text('Cancelar'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _enviando
                                  ? null
                                  : _tokenValidado
                                  ? _redefinirSenha
                                  : _codigoEnviado
                                  ? _validarToken
                                  : _enviarRecuperacao,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: AppColors.primaryDark,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 14,
                                ),
                              ),
                              child: _enviando
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      _tokenValidado
                                          ? 'Salvar nova senha'
                                          : _codigoEnviado
                                          ? 'Validar token'
                                          : 'Enviar recuperação',
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _RegistrationDetailsPage extends StatefulWidget {
  const _RegistrationDetailsPage({required this.repository});

  final LocaJaRepository repository;

  @override
  State<_RegistrationDetailsPage> createState() =>
      _RegistrationDetailsPageState();
}

class _RegistrationDetailsPageState extends State<_RegistrationDetailsPage> {
  final _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _cpf = TextEditingController();
  final _rg = TextEditingController();
  final _birthDate = TextEditingController();
  final _cnhNumber = TextEditingController();
  final _cnhExpiry = TextEditingController();
  final _phone = TextEditingController();
  final _emergencyContact = TextEditingController();
  final _emergencyPhone = TextEditingController();
  final _zipCode = TextEditingController();
  final _address = TextEditingController();
  final _addressNumber = TextEditingController();
  final _complement = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _password = TextEditingController();
  final _passwordConfirmation = TextEditingController();
  XFile? _cnhFrontPhoto;
  XFile? _cnhBackPhoto;
  XFile? _facePhoto;
  var _cnhCategory = 'AB';
  var _acceptedTerms = false;
  var _enviando = false;
  var _selecionandoFoto = false;
  String? _ufSelecionada;
  String? _cidadeSelecionada;

  @override
  void initState() {
    super.initState();
    _recuperarFotoInterrompida();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _cpf.dispose();
    _rg.dispose();
    _birthDate.dispose();
    _cnhNumber.dispose();
    _cnhExpiry.dispose();
    _phone.dispose();
    _emergencyContact.dispose();
    _emergencyPhone.dispose();
    _zipCode.dispose();
    _address.dispose();
    _addressNumber.dispose();
    _complement.dispose();
    _city.dispose();
    _state.dispose();
    _password.dispose();
    _passwordConfirmation.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({required String tipo}) async {
    if (_selecionandoFoto) return;

    final source = _usarCameraParaRosto(tipo)
        ? ImageSource.camera
        : await showModalBottomSheet<ImageSource>(
            context: context,
            builder: (context) => SafeArea(
              child: Wrap(
                children: [
                  ListTile(
                    leading: const Icon(Icons.camera_alt_outlined),
                    title: const Text('Usar câmera'),
                    onTap: () => Navigator.pop(context, ImageSource.camera),
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_library_outlined),
                    title: const Text('Escolher da galeria'),
                    onTap: () => Navigator.pop(context, ImageSource.gallery),
                  ),
                ],
              ),
            ),
          );
    if (source == null) return;

    setState(() => _selecionandoFoto = true);
    XFile? photo;
    try {
      photo = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
        requestFullMetadata: false,
        preferredCameraDevice: kIsWeb
            ? CameraDevice.rear
            : tipo == 'rosto'
            ? CameraDevice.front
            : CameraDevice.rear,
      );
    } on PlatformException catch (error) {
      if (source == ImageSource.camera &&
          tipo == 'rosto' &&
          error.code == 'camera_unavailable') {
        try {
          photo = await _picker.pickImage(
            source: ImageSource.camera,
            imageQuality: 85,
            maxWidth: 1600,
            requestFullMetadata: false,
            preferredCameraDevice: CameraDevice.rear,
          );
        } on PlatformException {
          photo = null;
        }
      }
      if (photo == null) {
        if (!mounted) return;
        final mensagem = switch (error.code) {
          'camera_access_denied' =>
            'O acesso à câmera foi negado. Ative a permissão da câmera para o LocaJá nas configurações do aparelho.',
          'camera_unavailable' =>
            'A câmera não está disponível neste aparelho. Verifique se outro aplicativo não está usando a câmera.',
          'photo_access_denied' =>
            'O acesso às fotos foi negado. Permita o acesso nas configurações do aparelho.',
          _ => 'Não foi possível abrir a câmera. Escolha uma foto da galeria.',
        };
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(mensagem)));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível selecionar a foto. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _selecionandoFoto = false);
    }
    if (!mounted || photo == null) return;
    setState(() {
      switch (tipo) {
        case 'frente':
          _cnhFrontPhoto = photo;
        case 'verso':
          _cnhBackPhoto = photo;
        case 'rosto':
          _facePhoto = photo;
      }
    });
  }

  bool _usarCameraParaRosto(String tipo) {
    if (tipo != 'rosto' || kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  Future<void> _recuperarFotoInterrompida() async {
    final plataformaSuportada =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (!plataformaSuportada) return;

    LostDataResponse response;
    try {
      response = await _picker.retrieveLostData();
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
    if (!mounted ||
        response.isEmpty ||
        response.files == null ||
        response.files!.isEmpty) {
      return;
    }

    final photo = response.files!.first;
    setState(() => _facePhoto = photo);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('A foto do rosto foi recuperada.')),
    );
  }

  String? _validarObrigatorio(String? value) =>
      value == null || value.trim().isEmpty ? 'Campo obrigatório' : null;

  String? _validarDocumento(String? value, int tamanho, String nome) {
    final digitos = (value ?? '').replaceAll(RegExp(r'\D'), '');
    return digitos.length == tamanho ? null : 'Informe um $nome válido.';
  }

  String? _validarData(String? value, {required bool nascimento}) {
    final partes = (value ?? '').trim().split('/');
    if (partes.length != 3) return 'Use o formato dd/mm/aaaa.';
    final dia = int.tryParse(partes[0]);
    final mes = int.tryParse(partes[1]);
    final ano = int.tryParse(partes[2]);
    if (dia == null || mes == null || ano == null) {
      return 'Informe uma data válida.';
    }
    final data = DateTime(ano, mes, dia);
    if (data.day != dia || data.month != mes || data.year != ano) {
      return 'Informe uma data válida.';
    }
    final hoje = DateTime.now();
    if (nascimento) {
      final idade =
          hoje.year -
          ano -
          ((hoje.month < mes || (hoje.month == mes && hoje.day < dia)) ? 1 : 0);
      if (data.isAfter(hoje) || idade < 18) {
        return 'O locatario deve ter pelo menos 18 anos.';
      }
    } else if (!data.isAfter(hoje)) {
      return 'A CNH precisa estar dentro da validade.';
    }
    return null;
  }

  Widget _requiredField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    bool obscureText = false,
    String? helperText,
    String? Function(String?)? validator,
  }) {
    final decoration = InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      helperText: helperText,
      counterText: maxLength == 2 ? '' : null,
    );
    if (obscureText) {
      return PasswordFormField(
        controller: controller,
        autofocus: false,
        validator: validator ?? _validarObrigatorio,
        decoration: decoration,
      );
    }
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      obscureText: obscureText,
      validator: validator ?? _validarObrigatorio,
      decoration: decoration,
    );
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;
    if (_cnhFrontPhoto == null ||
        _cnhBackPhoto == null ||
        _facePhoto == null ||
        !_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Adicione as fotos da frente e do verso da CNH, uma foto do rosto e aceite os termos.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    late final Uint8List frenteCnh;
    late final Uint8List versoCnh;
    late final Uint8List fotoRosto;
    try {
      frenteCnh = await _cnhFrontPhoto!.readAsBytes();
      versoCnh = await _cnhBackPhoto!.readAsBytes();
      fotoRosto = await _facePhoto!.readAsBytes();
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não foi possível ler as imagens selecionadas. Selecione os documentos novamente.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _enviando = true);
    try {
      final dataNascimento = _birthDate.text.trim().split('/');
      final dataValidadeCnh = _cnhExpiry.text.trim().split('/');
      final idCliente = await authApi.cadastrarCliente({
        'nome': _name.text.trim(),
        'cpf': _cpf.text.trim(),
        'rg': _rg.text.trim(),
        'data_nascimento':
            '${dataNascimento[2]}-${dataNascimento[1]}-${dataNascimento[0]}',
        'endereco': {
          'cep': _zipCode.text.trim(),
          'logradouro': _address.text.trim(),
          'numero': _addressNumber.text.trim(),
          'complemento': _complement.text.trim(),
          'cidade': _city.text.trim(),
          'uf': _state.text.trim(),
        },
        'registro_habilitacao': {
          'numero_registro': _cnhNumber.text.trim(),
          'categoria': _cnhCategory,
          'data_validade':
              '${dataValidadeCnh[2]}-${dataValidadeCnh[1]}-${dataValidadeCnh[0]}',
        },
        'telefone': _phone.text.trim(),
        'nome_contato_emergencia': _emergencyContact.text.trim(),
        'telefone_contato_emergencia': _emergencyPhone.text.trim(),
        'email': _email.text.trim(),
        'senha': _password.text,
      });
      await authApi.enviarFotosCliente(
        idCliente: idCliente,
        frenteCnh: frenteCnh,
        versoCnh: versoCnh,
        rosto: fotoRosto,
      );
      if (!mounted) return;
      final cadastro = CadastroCliente(
        id: idCliente.toString(),
        nome: _name.text.trim(),
        email: _email.text.trim(),
        cpf: _cpf.text.trim(),
        documentoIdentidade: _rg.text.trim(),
        dataNascimento: _birthDate.text.trim(),
        telefone: _phone.text.trim(),
        contatoEmergencia: _emergencyContact.text.trim(),
        telefoneEmergencia: _emergencyPhone.text.trim(),
        cep: _zipCode.text.trim(),
        endereco: _address.text.trim(),
        numeroEndereco: _addressNumber.text.trim(),
        complemento: _complement.text.trim(),
        cidade: _city.text.trim(),
        estado: _state.text.trim(),
        numeroCnh: _cnhNumber.text.trim(),
        categoriaCnh: _cnhCategory,
        validadeCnh: _cnhExpiry.text.trim(),
        fotoFrenteCnh: frenteCnh,
        fotoVersoCnh: versoCnh,
        fotoRosto: fotoRosto,
      );
      widget.repository.adicionarCadastroCliente(cadastro);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cadastro enviado. Aguarde a validação da equipe para acessar sua conta.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on AuthApiException catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(erro.message)));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cadastro de cliente',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(Icons.swipe_vertical, color: AppColors.primary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Preencha o formulario completo abaixo. Role para baixo para acessar todos os campos.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Form(
            key: _formKey,
            child: Column(
              children: [
                _RegistrationSection(
                  title: 'Dados pessoais',
                  subtitle: 'Identificação e dados básicos do locatário.',
                  child: Column(
                    children: [
                      _requiredField(
                        controller: _name,
                        label: 'Nome completo',
                        icon: Icons.person_outline,
                        capitalization: TextCapitalization.words,
                        validator: (value) {
                          final parts = (value ?? '')
                              .trim()
                              .split(RegExp(r'\s+'))
                              .where((part) => part.isNotEmpty);
                          return parts.length < 2
                              ? 'Informe nome e sobrenome.'
                              : null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _requiredField(
                        controller: _email,
                        label: 'E-mail',
                        icon: Icons.mail_outline,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) =>
                            RegExp(
                              r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                            ).hasMatch(value ?? '')
                            ? null
                            : 'Informe um e-mail válido.',
                      ),
                      const SizedBox(height: 12),
                      _requiredField(
                        controller: _cpf,
                        label: 'CPF',
                        icon: Icons.person_pin_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [documentos.CpfInputFormatter()],
                        validator: documentos.validarCpf,
                      ),
                      const SizedBox(height: 12),
                      _requiredField(
                        controller: _rg,
                        label: 'RG ou documento de identidade',
                        icon: Icons.assignment_ind_outlined,
                      ),
                      const SizedBox(height: 12),
                      _requiredField(
                        controller: _birthDate,
                        label: 'Data de nascimento (dd/mm/aaaa)',
                        icon: Icons.cake_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [DateInputFormatter()],
                        validator: (value) =>
                            _validarData(value, nascimento: true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _RegistrationSection(
                  title: 'Contato e emergência',
                  subtitle: 'Use telefones que possam receber contato.',
                  child: Column(
                    children: [
                      _requiredField(
                        controller: _phone,
                        label: 'Celular com DDD',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          final digits = (value ?? '').replaceAll(
                            RegExp(r'\D'),
                            '',
                          );
                          return digits.length == 10 || digits.length == 11
                              ? null
                              : 'Informe um telefone com DDD.';
                        },
                      ),
                      const SizedBox(height: 12),
                      _requiredField(
                        controller: _emergencyContact,
                        label: 'Nome do contato de emergência',
                        icon: Icons.contact_emergency_outlined,
                      ),
                      const SizedBox(height: 12),
                      _requiredField(
                        controller: _emergencyPhone,
                        label: 'Telefone do contato de emergência',
                        icon: Icons.phone_in_talk_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          final digits = (value ?? '').replaceAll(
                            RegExp(r'\D'),
                            '',
                          );
                          return digits.length == 10 || digits.length == 11
                              ? null
                              : 'Informe um telefone com DDD.';
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _RegistrationSection(
                  title: 'Endereço residencial',
                  subtitle: 'Endereço para cadastro e contato.',
                  child: Column(
                    children: [
                      _requiredField(
                        controller: _zipCode,
                        label: 'CEP',
                        icon: Icons.markunread_mailbox_outlined,
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                            _validarDocumento(value, 8, 'CEP'),
                      ),
                      const SizedBox(height: 12),
                      _requiredField(
                        controller: _address,
                        label: 'Logradouro (rua/avenida)',
                        icon: Icons.home_outlined,
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 360;
                          final numero = _requiredField(
                            controller: _addressNumber,
                            label: 'Número',
                            icon: Icons.pin_outlined,
                          );
                          final complemento = TextFormField(
                            controller: _complement,
                            decoration: const InputDecoration(
                              labelText: 'Complemento (opcional)',
                            ),
                          );
                          final cidade = DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _cidadeSelecionada,
                            decoration: const InputDecoration(
                              labelText: 'Cidade',
                              prefixIcon: Icon(Icons.location_city_outlined),
                            ),
                            items:
                                (_cidadesPorUf[_ufSelecionada] ??
                                        const <String>[])
                                    .map(
                                      (cidade) => DropdownMenuItem(
                                        value: cidade,
                                        child: Text(
                                          cidade,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged: _ufSelecionada == null
                                ? null
                                : (value) => setState(() {
                                    _cidadeSelecionada = value;
                                    _city.text = value ?? '';
                                  }),
                            validator: (value) =>
                                value == null ? 'Selecione a cidade.' : null,
                          );
                          final uf = DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _ufSelecionada,
                            decoration: const InputDecoration(
                              labelText: 'UF',
                              prefixIcon: Icon(Icons.map_outlined),
                            ),
                            items: _ufs
                                .map(
                                  (uf) => DropdownMenuItem(
                                    value: uf,
                                    child: Text(uf),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(() {
                              _ufSelecionada = value;
                              _state.text = value ?? '';
                              _cidadeSelecionada = null;
                              _city.clear();
                            }),
                            validator: (value) =>
                                value == null ? 'Selecione a UF.' : null,
                          );

                          if (compact) {
                            return Column(
                              children: [
                                numero,
                                const SizedBox(height: 14),
                                complemento,
                                const SizedBox(height: 14),
                                cidade,
                                const SizedBox(height: 14),
                                uf,
                              ],
                            );
                          }
                          return Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(child: numero),
                                  const SizedBox(width: 14),
                                  Expanded(child: complemento),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(child: cidade),
                                  const SizedBox(width: 14),
                                  SizedBox(width: 104, child: uf),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _RegistrationSection(
                  title: 'Carteira de habilitacao',
                  subtitle:
                      'Para locar uma moto, será necessário validar uma CNH compatível e vigente.',
                  child: Column(
                    children: [
                      _requiredField(
                        controller: _cnhNumber,
                        label: 'Número de registro da CNH',
                        icon: Icons.credit_card_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        validator: documentos.validarCnh,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _cnhCategory,
                        decoration: const InputDecoration(
                          labelText: 'Categoria da CNH',
                          prefixIcon: Icon(Icons.two_wheeler),
                        ),
                        items: const ['A', 'AB', 'AC', 'AD', 'AE'].map((
                          categoria,
                        ) {
                          return DropdownMenuItem(
                            value: categoria,
                            child: Text(categoria),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _cnhCategory = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      _requiredField(
                        controller: _cnhExpiry,
                        label: 'Validade da CNH (dd/mm/aaaa)',
                        icon: Icons.event_available_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [DateInputFormatter()],
                        validator: (value) =>
                            _validarData(value, nascimento: false),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _RegistrationSection(
                  title: 'Documentos e verificação',
                  subtitle:
                      'As imagens serão enviadas ao servidor junto com o cadastro para análise.',
                  child: Column(
                    children: [
                      _PhotoPickerCard(
                        title: 'Frente da CNH',
                        description:
                            'Fotografe a frente inteira, com os dados legiveis.',
                        photo: _cnhFrontPhoto,
                        icon: Icons.badge_outlined,
                        onPressed: () => _pickPhoto(tipo: 'frente'),
                      ),
                      const SizedBox(height: 10),
                      _PhotoPickerCard(
                        title: 'Verso da CNH',
                        description: 'Fotografe o verso inteiro, sem cortes.',
                        photo: _cnhBackPhoto,
                        icon: Icons.badge_outlined,
                        onPressed: () => _pickPhoto(tipo: 'verso'),
                      ),
                      const SizedBox(height: 10),
                      _PhotoPickerCard(
                        title: 'Foto do rosto',
                        description:
                            'Use um local iluminado e olhe para a câmera.',
                        photo: _facePhoto,
                        icon: Icons.face_retouching_natural_outlined,
                        onPressed: () => _pickPhoto(tipo: 'rosto'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _RegistrationSection(
                  title: 'Segurança da conta',
                  subtitle: 'Crie uma senha que não use em outros serviços.',
                  child: Column(
                    children: [
                      _requiredField(
                        controller: _password,
                        label: 'Senha',
                        icon: Icons.lock_outline,
                        obscureText: true,
                        helperText:
                            'Mínimo de 8 caracteres, com letra e número.',
                        validator: (value) {
                          final senha = value ?? '';
                          if (senha.length < 8 ||
                              !RegExp(r'[A-Za-z]').hasMatch(senha) ||
                              !RegExp(r'\d').hasMatch(senha)) {
                            return 'Use ao menos 8 caracteres, uma letra e um número.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _requiredField(
                        controller: _passwordConfirmation,
                        label: 'Confirme sua senha',
                        icon: Icons.lock_reset_outlined,
                        obscureText: true,
                        validator: (value) => value != _password.text
                            ? 'As senhas não coincidem.'
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _acceptedTerms,
                  onChanged: (value) =>
                      setState(() => _acceptedTerms = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'Li e aceito os termos de uso e a política de privacidade demonstrativos.',
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _enviando ? null : _createAccount,
                    icon: _enviando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _enviando ? 'Enviando...' : 'Cadastrar cliente',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RegistrationSection extends StatelessWidget {
  const _RegistrationSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.muted, height: 1.4),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    ),
  );
}

class _PhotoPickerCard extends StatelessWidget {
  const _PhotoPickerCard({
    required this.title,
    required this.description,
    required this.photo,
    required this.icon,
    required this.onPressed,
  });

  final String title;
  final String description;
  final XFile? photo;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.all(12),
      ),
      icon: photo == null
          ? Icon(icon)
          : FutureBuilder<List<int>>(
              future: photo!.readAsBytes(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return Icon(icon);
                return Image.memory(
                  Uint8List.fromList(snapshot.data!),
                  width: 42,
                  height: 42,
                  fit: BoxFit.cover,
                );
              },
            ),
      label: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title),
          Text(
            photo == null
                ? description
                : 'Foto selecionada. Toque para trocar.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
