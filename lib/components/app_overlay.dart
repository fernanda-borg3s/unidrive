import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';


class AppOverlay extends StatelessWidget {
  const AppOverlay({
    super.key,
    this.title,
    this.titleWeight = FontWeight.w700,
    this.headerIcon,
    this.image,
    this.child,
    this.contentPadding = const EdgeInsets.fromLTRB(16, 16, 16, 0),
    this.buttons = const [],
    this.showHandle = true,
    this.showClose = true,
    this.showDivider = true,
    this.onClose,
  });

  final String? title;
  final FontWeight titleWeight;

  /// Ícone opcional acima do título.
  final IconData? headerIcon;

  /// Imagem opcional acima do título (ex.: AppImage, Image.asset).
  final Widget? image;

  /// Conteúdo do painel (rola se for maior que a tela).
  final Widget? child;
  final EdgeInsetsGeometry contentPadding;

  /// Botões exibidos no rodapé do painel.
  final List<Widget> buttons;

  final bool showHandle;
  final bool showClose;
  final bool showDivider;

  /// Por padrão fecha a tela (Navigator.maybePop).
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: AppColors.colorWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _topBar(context),
            if (image != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: image,
              ),
            if (headerIcon != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Icon(
                  headerIcon,
                  size: 40,
                  color: AppColors.colorPrimary,
                ),
              ),
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.montserrat(
                    fontSize: 20,
                    fontWeight: titleWeight,
                    color: AppColors.text,
                  ),
                ),
              ),
            if (showDivider)
              const Divider(height: 1, thickness: 1, color: AppColors.border),
            if (child != null)
              Flexible(
                child: SingleChildScrollView(
                  padding: contentPadding,
                  child: child,
                ),
              ),
            if (buttons.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < buttons.length; i++) ...[
                      if (i > 0) const SizedBox(height: 12),
                      buttons[i],
                    ],
                  ],
                ),
              )
            else
              const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    if (!showHandle && !showClose) return const SizedBox(height: 16);

    return SizedBox(
      height: 40,
      child: Stack(
        children: [
          if (showHandle)
            Center(
              child: Container(
                width: 134,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          if (showClose)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.close, size: 20, color: Colors.black87),
                onPressed: onClose ?? () => Navigator.maybePop(context),
              ),
            ),
        ],
      ),
    );
  }
}