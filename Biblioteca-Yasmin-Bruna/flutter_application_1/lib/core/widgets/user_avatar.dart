// =============================================================================
// user_avatar.dart — o círculo com as iniciais
// =============================================================================

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Círculo cor de pêssego com as iniciais do nome (ex.: "Rui Moura" -> "RM").
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  /// Primeira letra do primeiro e do último nome, em maiúsculas.
  static String initialsOf(String name) {
    // trim() tira espaços nas pontas; split com RegExp(r'\s+') separa por um ou
    // mais espaços; where() fica só com os pedaços não vazios.
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Escolhe o estilo da letra conforme o tamanho do círculo.
    // Avatares grandes usam a fonte dos títulos (serifa), como no Figma.
    final style = size >= 80
        ? theme.textTheme.headlineMedium
        : theme.textTheme.labelLarge;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.fundoPessego,
        shape: BoxShape.circle,
      ),
      child: Text(
        initialsOf(name),
        style: style?.copyWith(color: AppColors.textoBarro),
      ),
    );
  }
}
