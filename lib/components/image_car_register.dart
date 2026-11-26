import 'package:flutter/material.dart';

/// Imagem que aceita URL (http...) ou asset, com fallback se faltar/falhar.
class ImageCarRegister extends StatelessWidget {
  const ImageCarRegister(
    this.src, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  final String? src;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Widget mostrado quando não há imagem ou ela falha ao carregar.
  final Widget? fallback;

  Widget _fallback() =>
      fallback ??
      Container(
        width: width,
        height: height,
        color: const Color(0xFFE5E5EA),
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: Colors.white),
      );

  @override
  Widget build(BuildContext context) {
    final s = src;
    if (s == null || s.isEmpty) return _fallback();

    if (s.startsWith('http')) {
      return Image.network(
        s,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }
    return Image.asset(
      s,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }
}