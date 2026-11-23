import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'package:file_saver/file_saver.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../data/api_autenticacao.dart';
import '../data/contratos_api.dart';
import '../widgets/contrato_pdf_viewer.dart';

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
  Map<String, dynamic>? _documento;
  Future<Uint8List>? _pdf;
  Uint8List? _foto;
  Map<String, Object?>? _localizacao;
  String? _erro;
  bool _aceito = false;
  bool _leituraConcluida = false;
  bool _ocupado = false;
  final _assinaturaKey = GlobalKey();
  final List<List<Offset>> _tracos = [];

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
    if (mounted) {
      setState(() {
        _documento = value;
        final assinatura = value['assinatura'] as Map?;
        _pdf = _api.baixarPdf(
          value['id_documento'] as String,
          assinado: assinatura?['status'] == 'ASSINADO',
        );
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

  Future<void> _enviar() => _executar(() async {
    if (!_aceito ||
        _foto == null ||
        _localizacao == null ||
        _senha.text.isEmpty ||
        _tracos.isEmpty) {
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
    final bytes = await _api.baixarPdf(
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
                      leading: const Icon(Icons.error_outline, color: Color(0xFFC62828), size: 30),
                      title: const Text(
                        'Assinatura não aprovada',
                        style: TextStyle(color: Color(0xFFC62828), fontWeight: FontWeight.w800),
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
                  'Visualização do contrato. Use a barra do visualizador para ampliar, pesquisar e navegar entre as páginas.',
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: MediaQuery.sizeOf(context).height < 760 ? 600 : 760,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                    ),
                    child: FutureBuilder<Uint8List>(
                      future: _pdf,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Center(
                            child: Text(
                              'Não foi possível exibir o PDF. Tente atualizar ou baixar o contrato.',
                            ),
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        return ContratoPdfViewer(
                          key: ObjectKey(snapshot.data),
                          bytes: snapshot.data!,
                        );
                      },
                    ),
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
                  const Text('Assine no espaço abaixo com o dedo ou o mouse.'),
                  const SizedBox(height: 8),
                  Container(
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                    ),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (details) =>
                          setState(() => _tracos.add([details.localPosition])),
                      onPanUpdate: (details) => setState(
                        () => _tracos.last.add(details.localPosition),
                      ),
                      child: ClipRect(
                        child: RepaintBoundary(
                          key: _assinaturaKey,
                          child: CustomPaint(
                            painter: _AssinaturaPainter(_tracos),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _ocupado ? null : () => setState(_tracos.clear),
                    child: const Text('Limpar assinatura'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _senha,
                    obscureText: true,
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
                            _tracos.isEmpty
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
      for (var i = 1; i < traco.length; i++) {
        canvas.drawLine(traco[i - 1], traco[i], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AssinaturaPainter oldDelegate) => true;
}
