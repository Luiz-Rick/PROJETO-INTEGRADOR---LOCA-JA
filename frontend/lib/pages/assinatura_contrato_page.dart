import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'package:file_saver/file_saver.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../data/api_autenticacao.dart';
import '../data/contratos_api.dart';
import '../widgets/contrato_leitura.dart';
import '../widgets/password_field.dart';

class AssinaturaContratoPage extends StatefulWidget {
  const AssinaturaContratoPage({super.key, required this.locacaoId, this.api});
  final int locacaoId;
  final ContratosApi? api;

  @override
  State<AssinaturaContratoPage> createState() => _AssinaturaContratoPageState();
}

class _AssinaturaContratoPageState extends State<AssinaturaContratoPage> {
  late final _api = widget.api ?? contratosApi;
  final _senha = TextEditingController();
  final _nomeAssinatura = TextEditingController();
  Map<String, dynamic>? _documento;
  Uint8List? _pdfBytes;
  bool _pdfAssinado = false;
  Uint8List? _foto;
  Map<String, Object?>? _localizacao;
  String? _erro;
  bool _aceito = false;
  bool _leituraConcluida = false;
  bool _ocupado = false;
  final _assinaturaKey = GlobalKey();
  final List<List<Offset>> _tracos = [];
  String? _assinaturaDigitada;

  bool get _assinaturaPronta =>
      _tracos.isNotEmpty || _assinaturaDigitada != null;

  @override
  void initState() {
    super.initState();
    _senha.addListener(_atualizarSenha);
    _carregar();
  }

  void _atualizarSenha() => setState(() {});

  @override
  void dispose() {
    _senha.removeListener(_atualizarSenha);
    _senha.clear();
    _senha.dispose();
    _nomeAssinatura.dispose();
    _foto = null;
    super.dispose();
  }

  Future<void> _executar(Future<void> Function() action) async {
    setState(() {
      _ocupado = true;
      _erro = null;
    });
    try {
      await action();
    } on AuthApiException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _erro =
              'Não foi possível concluir. Confira as permissões e tente novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _carregar() => _executar(() async {
    final value = await _api.documento(widget.locacaoId);
    final signature = value['assinatura'];
    final signed = signature is Map && signature['status'] == 'ASSINADO';
    final pdf = await _api.baixarPdf(
      value['id_documento'] as String,
      assinado: signed,
    );
    if (mounted) {
      setState(() {
        _documento = value;
        _pdfBytes = pdf;
        _pdfAssinado = signed;
      });
    }
  });

  Future<void> _capturarFoto() => _executar(() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      maxWidth: 1600,
      imageQuality: 90,
    );
    if (image == null) return;
    final bytes = await image.readAsBytes();
    if (bytes.length > 5000000) {
      throw const AuthApiException('A foto deve ter até 5 MB.');
    }
    if (mounted) setState(() => _foto = bytes);
  });

  Future<void> _capturarLocalizacao() => _executar(() async {
    if (!kIsWeb) {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const AuthApiException('Ative a localização do aparelho.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const AuthApiException(
          'Permita a localização para registrar a assinatura.',
        );
      }
    }
    late final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 25),
        ),
      );
    } catch (_) {
      throw const AuthApiException(
        'Não foi possível obter a localização. Permita o acesso no navegador ou aparelho, ative a localização e tente novamente.',
      );
    }
    if (mounted) {
      setState(
        () => _localizacao = {
          'latitude': position.latitude,
          'longitude': position.longitude,
          'precisao_metros': position.accuracy,
          'capturada_em': position.timestamp.toUtc().toIso8601String(),
        },
      );
    }
  });

  Future<void> _adotarAssinatura() async {
    final formKey = GlobalKey<FormState>();
    _nomeAssinatura.text =
        _assinaturaDigitada ?? (_documento?['nome_assinante'] as String? ?? '');
    final nome = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adotar assinatura com letras'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: _nomeAssinatura,
            autofocus: true,
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Seu nome para assinar',
              helperText: 'Digite o nome que será mostrado no contrato.',
            ),
            validator: (value) {
              final nome = value?.trim().replaceAll(RegExp(r'\s+'), ' ') ?? '';
              if (nome.length < 3 ||
                  !RegExp(
                    r"^[A-Za-zÀ-ÖØ-öø-ÿ]+(?:[ '-][A-Za-zÀ-ÖØ-öø-ÿ]+)*$",
                  ).hasMatch(nome)) {
                return 'Digite seu nome usando letras.';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(
                  _nomeAssinatura.text.trim().replaceAll(RegExp(r'\s+'), ' '),
                );
              }
            },
            child: const Text('Adotar assinatura'),
          ),
        ],
      ),
    );
    if (!mounted || nome == null) return;
    setState(() {
      _tracos.clear();
      _assinaturaDigitada = nome;
    });
  }

  void _assinarAMao() => setState(() {
    _assinaturaDigitada = null;
    _tracos.clear();
  });

  void _limparAssinatura() => setState(() {
    _assinaturaDigitada = null;
    _nomeAssinatura.clear();
    _tracos.clear();
  });

  Future<void> _enviar() => _executar(() async {
    if (!_aceito ||
        _foto == null ||
        _localizacao == null ||
        _senha.text.isEmpty ||
        !_assinaturaPronta) {
      throw const AuthApiException(
        'Leia e aceite o contrato, assine, capture a foto e a localização e confirme sua senha.',
      );
    }
    final boundary =
        _assinaturaKey.currentContext!.findRenderObject()
            as RenderRepaintBoundary;
    final imagem = await boundary.toImage(pixelRatio: 2);
    final bytes = await imagem.toByteData(format: ui.ImageByteFormat.png);
    imagem.dispose();
    if (bytes == null) {
      throw const AuthApiException('Não foi possível registrar a assinatura.');
    }
    final assinatura = await _api.assinar(
      documentoId: _documento!['id_documento'] as String,
      hash: _documento!['sha256_documento'] as String,
      senha: _senha.text,
      foto: _foto!,
      assinaturaManuscrita: bytes.buffer.asUint8List(),
      tipoAssinatura: _assinaturaDigitada == null ? 'DESENHADA' : 'DIGITADA',
      nomeAssinatura: _assinaturaDigitada,
      localizacao: _localizacao!,
      aceito: _aceito,
    );
    _senha.clear();
    if (mounted) {
      setState(() {
        _foto = null;
        _localizacao = null;
        _documento = {..._documento!, 'assinatura': assinatura};
      });
    }
  });

  Future<void> _baixar(bool signed) => _executar(() async {
    final bytes = _pdfBytes != null && _pdfAssinado == signed
        ? _pdfBytes!
        : await _api.baixarPdf(
            _documento!['id_documento'] as String,
            assinado: signed,
          );
    final name = signed ? 'contrato-assinado' : 'contrato-para-leitura';
    final mobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (mobile) {
      await FileSaver.instance.saveAs(
        name: name,
        bytes: bytes,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
      );
    } else {
      await FileSaver.instance.saveFile(
        name: name,
        bytes: bytes,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
      );
    }
  });

  @override
  Widget build(BuildContext context) {
    final document = _documento;
    final signature = document?['assinatura'] as Map?;
    final status = signature?['status'];
    final concluido = status == 'ASSINADO';
    final emAnalise = status == 'EM_ANALISE';
    return Scaffold(
      appBar: AppBar(title: const Text('Contrato e assinatura')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (_ocupado) const LinearProgressIndicator(),
              if (_erro != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(_erro!),
                  ),
                ),
              if (document == null) ...[
                const Text(
                  'Os dados do contrato são preenchidos a partir do seu cadastro e da locação. A equipe deve completar os dados que ainda faltarem.',
                ),
                TextButton(
                  onPressed: _ocupado ? null : _carregar,
                  child: const Text('Tentar carregar contrato'),
                ),
              ] else ...[
                Text(
                  concluido
                      ? 'Contrato assinado e validado'
                      : emAnalise
                      ? 'Aceite recebido — análise facial pendente'
                      : 'Leia seu contrato antes de assinar',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                if (concluido)
                  const Text(
                    'A cópia assinada foi colocada na fila de envio ao e-mail cadastrado. Você também pode baixar o PDF abaixo.',
                  ),
                if (emAnalise)
                  const Text(
                    'A assinatura será concluída após a equipe conferir sua foto com o documento. A retirada permanece bloqueada até a aprovação.',
                  ),
                if (status == 'REJEITADA')
                  Card(
                    color: const Color(0xFFFFEBEE),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(
                        Icons.error_outline,
                        color: Color(0xFFC62828),
                        size: 30,
                      ),
                      title: const Text(
                        'Assinatura não aprovada',
                        style: TextStyle(
                          color: Color(0xFFC62828),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(
                        'Nova captura necessária. Motivo: ${signature?['motivo_analise'] ?? 'Não informado.'}',
                        style: const TextStyle(color: Color(0xFF8E0000)),
                      ),
                    ),
                  ),
                Wrap(
                  spacing: 12,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _ocupado ? null : () => _baixar(concluido),
                      icon: const Icon(Icons.download),
                      label: Text(
                        concluido
                            ? 'Baixar contrato assinado'
                            : 'Baixar contrato para leitura',
                      ),
                    ),
                    TextButton(
                      onPressed: _ocupado ? null : _carregar,
                      child: const Text('Atualizar situação'),
                    ),
                  ],
                ),
                SelectableText(
                  'SHA-256 do documento apresentado: ${document['sha256_documento']}',
                ),
                const Divider(height: 32),
                const Text(
                  'Leia abaixo o mesmo arquivo PDF que será baixado e preservado na assinatura.',
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 620,
                  child: _pdfBytes == null
                      ? const Center(child: CircularProgressIndicator())
                      : ContratoLeitura(
                          bytes: _pdfBytes!,
                          // O contrato ainda não assinado é mostrado a partir
                          // do HTML imutável que originou o PDF. Após a
                          // aprovação, o PDF assinado continua sendo a fonte
                          // para preservar o recibo de assinatura.
                          html: concluido ? null : document['html'] as String?,
                        ),
                ),
                if (!concluido && !emAnalise) ...[
                  const Divider(height: 32),
                  FilledButton.icon(
                    onPressed: _ocupado
                        ? null
                        : () => setState(() => _leituraConcluida = true),
                    icon: Icon(
                      _leituraConcluida
                          ? Icons.check_circle
                          : Icons.keyboard_double_arrow_down,
                    ),
                    label: Text(
                      _leituraConcluida
                          ? 'Leitura concluída'
                          : 'Desça até o final e confirme a leitura',
                    ),
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    value: _aceito,
                    onChanged: _ocupado || !_leituraConcluida
                        ? null
                        : (v) => setState(() => _aceito = v ?? false),
                    title: Text(document['aceite'] as String),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  const Text(
                    'A foto será armazenada criptografada para análise restrita e comprovação do aceite. A captura não realiza prova de vida nem reconhecimento facial automatizado. A localização é informada pelo aparelho.',
                  ),
                  const SizedBox(height: 16),
                  if (_foto != null)
                    SizedBox(height: 180, child: Image.memory(_foto!)),
                  Wrap(
                    spacing: 12,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _ocupado || !_aceito ? null : _capturarFoto,
                        icon: const Icon(Icons.camera_front),
                        label: Text(
                          _foto == null ? 'Fotografar rosto' : 'Refazer foto',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _ocupado || !_aceito
                            ? null
                            : _capturarLocalizacao,
                        icon: const Icon(Icons.location_on),
                        label: Text(
                          _localizacao == null
                              ? 'Registrar localização'
                              : 'Atualizar localização',
                        ),
                      ),
                    ],
                  ),
                  if (_localizacao != null)
                    Text(
                      'Localização registrada, precisão de ${_localizacao!['precisao_metros']} metros. Assine em até 5 minutos.',
                    ),
                  const SizedBox(height: 16),
                  const Text(
                    'Assine com o dedo ou mouse, ou adote seu nome digitado como assinatura.',
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                    ),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: _assinaturaDigitada != null
                          ? null
                          : (details) => setState(
                              () => _tracos.add([details.localPosition]),
                            ),
                      onPanUpdate: _assinaturaDigitada != null
                          ? null
                          : (details) => setState(
                              () => _tracos.last.add(details.localPosition),
                            ),
                      child: ClipRect(
                        child: RepaintBoundary(
                          key: _assinaturaKey,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _AssinaturaPainter(_tracos),
                                ),
                              ),
                              if (_assinaturaDigitada != null)
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Center(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          _assinaturaDigitada!,
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontSize: 48,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _ocupado ? null : _assinarAMao,
                        icon: const Icon(Icons.draw_outlined),
                        label: const Text('Assinar'),
                      ),
                      TextButton(
                        onPressed: _ocupado ? null : _limparAssinatura,
                        child: const Text('Limpar assinatura'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _ocupado ? null : _adotarAssinatura,
                        icon: const Icon(Icons.text_fields),
                        label: const Text('Adotar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  PasswordTextField(
                    controller: _senha,
                    enableSuggestions: false,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Confirme a senha da sua conta',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed:
                        _ocupado ||
                            !_aceito ||
                            _foto == null ||
                            _localizacao == null ||
                            _senha.text.isEmpty ||
                            !_assinaturaPronta
                        ? null
                        : _enviar,
                    child: const Text('Enviar aceite para análise facial'),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AssinaturaPainter extends CustomPainter {
  _AssinaturaPainter(this.tracos);
  final List<List<Offset>> tracos;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final traco in tracos) {
      if (traco.length == 1) {
        canvas.drawCircle(traco.first, paint.strokeWidth / 2, paint);
      }
      for (var i = 1; i < traco.length; i++) {
        canvas.drawLine(traco[i - 1], traco[i], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AssinaturaPainter oldDelegate) => true;
}
