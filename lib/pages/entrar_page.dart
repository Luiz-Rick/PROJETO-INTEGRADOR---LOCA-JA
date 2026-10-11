import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/app_repository.dart';
import '../theme/app_theme.dart';

class EntrarPage extends StatefulWidget {
  const EntrarPage({super.key, required this.onLogin});

  final void Function(PerfilAcesso perfil, String email) onLogin;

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
          padding: const EdgeInsets.fromLTRB(20, 54, 20, 0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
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
                    const SizedBox(height: 16),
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
                      ],
                      selected: {_perfilSelecionado},
                      onSelectionChanged: (selection) => setState(
                        () => _perfilSelecionado = selection.first,
                      ),
                    ),
                    const SizedBox(height: 16),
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
                          ),
                          if (_perfilSelecionado == PerfilAcesso.cliente)
                            _SignupForm(onContinue: _openRegistration)
                          else
                            const Center(
                              child: Text(
                                'Contas de administrador sao provisionadas pela equipe. O cadastro publico e exclusivo para clientes.',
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

  static void _openRegistration(
    BuildContext context,
    String name,
    String email,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _RegistrationDetailsPage(name: name, email: email),
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.perfil, required this.onSubmit});

  final PerfilAcesso perfil;
  final void Function(PerfilAcesso perfil, String email) onSubmit;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _email = TextEditingController();
  final _senha = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _submit() {
    if (_email.text.trim().isEmpty || _senha.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe seu e-mail e sua senha.')),
      );
      return;
    }
    widget.onSubmit(widget.perfil, _email.text.trim());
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
            labelText: widget.perfil == PerfilAcesso.cliente
                ? 'E-mail do cliente'
                : 'E-mail do administrador',
            prefixIcon: Icon(Icons.mail_outline),
            hintText: 'voce@email.com',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _senha,
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Senha',
            prefixIcon: Icon(Icons.lock_outline),
            hintText: '********',
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'A autenticacao sera conectada ao backend. Neste prototipo, qualquer e-mail e senha informados abrem o painel selecionado.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.login),
          label: Text(
            widget.perfil == PerfilAcesso.cliente
                ? 'Entrar como cliente'
                : 'Entrar como administrador',
          ),
        ),
      ],
    );
  }
}

class _SignupForm extends StatefulWidget {
  const _SignupForm({required this.onContinue});

  final void Function(BuildContext context, String name, String email)
  onContinue;

  @override
  State<_SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<_SignupForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _continue() {
    final name = _name.text.trim();
    final email = _email.text.trim();
    if (name.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe seu nome completo e um e-mail valido.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    widget.onContinue(context, name, email);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(top: 18),
      children: [
        TextField(
          controller: _name,
          decoration: InputDecoration(
            labelText: 'Nome completo',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: 'E-mail',
            prefixIcon: Icon(Icons.mail_outline),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _continue,
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('Criar nova conta'),
        ),
      ],
    );
  }
}

class _RegistrationDetailsPage extends StatefulWidget {
  const _RegistrationDetailsPage({required this.name, required this.email});

  final String name;
  final String email;

  @override
  State<_RegistrationDetailsPage> createState() =>
      _RegistrationDetailsPageState();
}

class _RegistrationDetailsPageState extends State<_RegistrationDetailsPage> {
  final _picker = ImagePicker();
  final _cpf = TextEditingController();
  final _rg = TextEditingController();
  final _cnhNumber = TextEditingController();
  final _phone = TextEditingController();
  final _zipCode = TextEditingController();
  final _address = TextEditingController();
  final _addressNumber = TextEditingController();
  final _complement = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _password = TextEditingController();
  XFile? _cnhPhoto;
  XFile? _facePhoto;

  @override
  void dispose() {
    _cpf.dispose();
    _rg.dispose();
    _cnhNumber.dispose();
    _phone.dispose();
    _zipCode.dispose();
    _address.dispose();
    _addressNumber.dispose();
    _complement.dispose();
    _city.dispose();
    _state.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({required bool isCnh}) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Usar camera'),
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

    final photo = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (!mounted || photo == null) return;
    setState(() {
      if (isCnh) {
        _cnhPhoto = photo;
      } else {
        _facePhoto = photo;
      }
    });
  }

  void _createAccount() {
    final requiredData = [
      _cpf,
      _rg,
      _cnhNumber,
      _phone,
      _zipCode,
      _address,
      _addressNumber,
      _city,
      _state,
    ];
    if (requiredData.any((field) => field.text.trim().isEmpty) ||
        _cnhPhoto == null ||
        _facePhoto == null ||
        _password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Preencha CPF, RG, CNH, contato, endereco, as duas fotos e uma senha com pelo menos 6 caracteres.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Cadastro recebido! Em breve voce recebera um e-mail de confirmação.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstName = widget.name.split(' ').first;
    return Scaffold(
      appBar: AppBar(title: const Text('Finalizar cadastro')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ola, $firstName! Vamos finalizar seu cadastro.',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Agora vamos confirmar seus dados para manter sua conta segura.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.mail_outline),
                  title: Text(widget.email),
                  subtitle: const Text('E-mail da conta'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _cpf,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'CPF',
                    prefixIcon: Icon(Icons.person_pin_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _rg,
                  decoration: const InputDecoration(
                    labelText: 'RG',
                    prefixIcon: Icon(Icons.assignment_ind_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _cnhNumber,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Numero da CNH',
                    prefixIcon: Icon(Icons.credit_card_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Telefone',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Endereco residencial',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _zipCode,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'CEP',
                    prefixIcon: Icon(Icons.markunread_mailbox_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _address,
                  decoration: const InputDecoration(
                    labelText: 'Endereco',
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _addressNumber,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Numero'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _complement,
                        decoration: const InputDecoration(
                          labelText: 'Complemento',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _city,
                        decoration: const InputDecoration(labelText: 'Cidade'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 92,
                      child: TextField(
                        controller: _state,
                        textCapitalization: TextCapitalization.characters,
                        maxLength: 2,
                        decoration: const InputDecoration(
                          labelText: 'UF',
                          counterText: '',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _PhotoPickerCard(
                  title: 'Foto da CNH',
                  description: 'Mostre o documento com os dados legiveis.',
                  photo: _cnhPhoto,
                  icon: Icons.badge_outlined,
                  onPressed: () => _pickPhoto(isCnh: true),
                ),
                const SizedBox(height: 12),
                _PhotoPickerCard(
                  title: 'Foto do rosto',
                  description: 'Use um local iluminado e olhe para a camera.',
                  photo: _facePhoto,
                  icon: Icons.face_retouching_natural_outlined,
                  onPressed: () => _pickPhoto(isCnh: false),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Crie sua senha de acesso',
                    prefixIcon: Icon(Icons.lock_outline),
                    helperText: 'Use pelo menos 6 caracteres.',
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _createAccount,
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Concluir cadastro'),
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
      label: Expanded(
        child: Column(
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
      ),
    );
  }
}
