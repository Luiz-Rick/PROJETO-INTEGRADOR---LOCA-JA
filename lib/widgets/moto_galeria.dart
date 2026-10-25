import 'package:flutter/material.dart';

import '../data/motos.dart';
import '../theme/app_theme.dart';

class MotoFoto extends StatelessWidget {
  const MotoFoto({
    super.key,
    required this.moto,
    this.fit = BoxFit.contain,
    this.width,
    this.height,
  });

  final Moto moto;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (moto.fotos.isNotEmpty) {
      return Image.memory(
        moto.fotos.first,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => const _FotoIndisponivel(),
      );
    }
    return Image.asset(
      moto.imagem,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, _, _) => const _FotoIndisponivel(),
    );
  }
}

class MotoGaleria extends StatefulWidget {
  const MotoGaleria({super.key, required this.moto});

  final Moto moto;

  @override
  State<MotoGaleria> createState() => _MotoGaleriaState();
}

class _MotoGaleriaState extends State<MotoGaleria> {
  final _controller = PageController();
  var _currentPage = 0;

  @override
  void didUpdateWidget(covariant MotoGaleria oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moto.id != widget.moto.id ||
        oldWidget.moto.fotos.length != widget.moto.fotos.length) {
      _currentPage = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fotos = widget.moto.fotos;
    if (fotos.isEmpty) return MotoFoto(moto: widget.moto);

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: fotos.length,
          onPageChanged: (index) => setState(() => _currentPage = index),
          itemBuilder: (context, index) => ColoredBox(
            color: Colors.white,
            child: Image.memory(
              fotos[index],
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const _FotoIndisponivel(),
            ),
          ),
        ),
        if (fotos.length > 1)
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var index = 0; index < fotos.length; index++)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == _currentPage
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FotoIndisponivel extends StatelessWidget {
  const _FotoIndisponivel();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppColors.primarySoft,
    child: Center(
      child: Icon(Icons.two_wheeler, size: 64, color: AppColors.primary),
    ),
  );
}
