import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Campo usado em "Para onde?" / "De onde?" / passageiros.
///
/// Dois modos:
///  - Padrão (editable = false): é um "botão" que mostra um texto e chama
///    [onTap]. NÃO abre teclado (use para abrir outra tela de busca).
///  - Editável (editable = true): é um campo de texto de verdade, onde o
///    usuário digita. Use [controller], [onChanged] e [onSubmitted].
///
/// Por padrão é a versão arredondada (pílula). Use [InputSearchWhere.tile]
/// para a versão retangular com cantos menores e ícone/seta à direita.
class InputSearchWhere extends StatelessWidget {
  final Widget leading;
  final String hint;
  final VoidCallback? onTap;
  final bool boldHint;

  /// Widget opcional à direita (ex.: seta para cima/baixo).
  final Widget? trailing;

  /// true = o usuário pode digitar no campo.
  final bool editable;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final TextInputAction? textInputAction;

  final double height;
  final double radius;
  final Color borderColor;
  final double horizontalPadding;
  final double leadingGap;
  final Color? textColor;

  const InputSearchWhere({
    super.key,
    required this.leading,
    required this.hint,
    this.onTap,
    this.boldHint = false,
    this.trailing,
    this.editable = false,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.textInputAction,
    this.height = 56,
    this.radius = 30,
    this.borderColor = AppColors.colorSecondary,
    this.horizontalPadding = 20,
    this.leadingGap = 24,
    this.textColor,
  });

  /// Versão "tile": cantos menores, borda cinza, ícone azul à esquerda
  /// e [trailing] opcional à direita.
  factory InputSearchWhere.tile({
    Key? key,
    required IconData icon,
    required String hint,
    VoidCallback? onTap,
    Widget? trailing,
    bool editable = false,
    TextEditingController? controller,
    FocusNode? focusNode,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    bool autofocus = false,
    TextInputAction? textInputAction,
  }) {
    return InputSearchWhere(
      key: key,
      leading: Icon(icon, size: 22, color: AppColors.colorPrimary),
      hint: hint,
      onTap: onTap,
      trailing: trailing,
      editable: editable,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      textInputAction: textInputAction,
      height: 61,
      radius: 10,
      borderColor: AppColors.border,
      horizontalPadding: 16,
      leadingGap: 12,
      textColor: AppColors.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: 16,
      color: textColor,
      fontWeight: boldHint ? FontWeight.w600 : FontWeight.w500,
    );

    final row = Row(
      children: [
        SizedBox(width: 28, child: leading),
        SizedBox(width: leadingGap),
        Expanded(
          child: editable
              ? TextField(
                  controller: controller,
                  focusNode: focusNode,
                  autofocus: autofocus,
                  textInputAction: textInputAction ?? TextInputAction.search,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  style: textStyle,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: textStyle,
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                )
              : Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle,
                ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );

    final box = Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
      ),
      child: row,
    );

    // No modo editável o toque vai para o TextField (abre o teclado).
    if (editable) return box;

    return InkWell(
      borderRadius: BorderRadius.circular(radius),
      onTap: onTap,
      child: box,
    );
  }
}