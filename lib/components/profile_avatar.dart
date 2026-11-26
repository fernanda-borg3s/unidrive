import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Avatar circular com imagem, inicial do nome ou ícone de pessoa.
/// O selo de câmera só aparece quando [onEdit] é informado.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    this.image,
    this.label,
    this.size = 130,
    this.onEdit,
  });

  /// Se for null, mostra [label] ou um ícone de pessoa.
  final ImageProvider? image;

  /// Texto exibido quando não há imagem (ex.: inicial do nome).
  final String? label;
  final double size;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: CircleAvatar(
              backgroundColor: AppColors.border,
              backgroundImage: image, // Ex.: NetworkImage(url) ou AssetImage('assets/imagens/perfil.png').
              child: image == null
                  ? (label != null && label!.isNotEmpty
                        ? Text(
                            label!,
                            style: TextStyle(
                              fontSize: size * 0.42,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            Icons.person,
                            size: size * 0.5,
                            color: Colors.white,
                          ))
                  : null,
            ),
          ),
          if (onEdit != null)
            Positioned(
              right: 6,
              bottom: 14,
              child: GestureDetector(
                onTap: onEdit,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.colorTerciary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.photo_camera,
                    size: 11,
                    color: AppColors.colorSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
