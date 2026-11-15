import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_saver/file_saver.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../data/auth_api.dart';
import '../data/contratos_api.dart';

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
  Uint8List? _foto;
  Map<String, Object?>? _localizacao;
  String? _erro;
  bool _aceito = false;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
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
    if (mounted) setState(() => _documento = value);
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
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 25),
      ),
    );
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
        _senha.text.isEmpty) {
      throw const AuthApiException(
        'Leia e aceite o contrato, capture a foto e a localização e confirme sua senha.',
      );
    }
    final assinatura = await _api.assinar(
      documentoId: _documento!['id_documento'] as String,
      hash: _documento!['sha256_documento'] as String,
      senha: _senha.text,
      foto: _foto!,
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
                  Text(
                    'Nova captura necessária: ${signature?['motivo_analise'] ?? ''}',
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
                SelectableText(document['texto'] as String),
                if (!concluido && !emAnalise) ...[
                  const Divider(height: 32),
                  CheckboxListTile(
                    value: _aceito,
                    onChanged: _ocupado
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
                    onPressed: _ocupado ? null : _enviar,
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
