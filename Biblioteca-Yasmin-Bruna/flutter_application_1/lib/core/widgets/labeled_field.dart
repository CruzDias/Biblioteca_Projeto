// =============================================================================
// labeled_field.dart — campo de texto reutilizável
// =============================================================================
// Usado no login, no registo e no perfil: escreve-se uma vez, usa-se em todo o
// lado.
// =============================================================================

import 'package:material_ui/material_ui.dart';

/// Campo de texto com o rótulo **por cima** (como no Figma), em vez do
/// rótulo flutuante do Material. O rótulo é a primeira linha, em negrito.
class LabeledField extends StatelessWidget {
  // `required` = é obrigatório dar o valor. Os outros são opcionais.
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onFieldSubmitted,
    this.suffixIcon,
    this.helperText,
    this.textCapitalization = TextCapitalization.none,
    this.readOnly = false,
  });

  final String label;
  // O controller guarda o texto escrito no campo; a página lê-o em
  // `controller.text`.
  final TextEditingController controller;
  // Função que recebe o texto e devolve a mensagem de erro, ou null se estiver
  // tudo bem.
  final FormFieldValidator<String>? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;
  final Widget? suffixIcon;
  final String? helperText;
  final TextCapitalization textCapitalization;

  /// Mostra o valor sem deixar alterar.
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Column empilha widgets na vertical: rótulo, espaço, campo.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          readOnly: readOnly,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          onFieldSubmitted: onFieldSubmitted,
          textCapitalization: textCapitalization,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            suffixIcon: suffixIcon,
            helperText: helperText,
          ),
        ),
      ],
    );
  }
}
