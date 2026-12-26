// =============================================================================
// app_theme.dart — o aspeto de toda a app
// =============================================================================
// Um "tema" define uma vez como são os botões, campos e textos. Depois, numa
// página, basta escrever `FilledButton(...)` e ele já sai com o estilo certo.
// =============================================================================

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tema da app, construído a partir do guia de estilo do Figma.
///
/// - Títulos em **Lora** (serifa), texto em **Atkinson Hyperlegible**
///   (desenhada para ser muito legível, ajuda na acessibilidade).
/// - Botões e campos com cantos de 12 px e altura mínima de 48 dp (NF-U02).
///
/// [useWebFonts] = false evita descarregar fontes (usado nos testes).
ThemeData buildAppTheme({bool useWebFonts = true}) {
  // O ColorScheme dá um PAPEL a cada cor (principal, erro, superfície...). Os
  // widgets do Material escolhem a cor pelo papel. "on..." é a cor do que fica
  // POR CIMA (ex.: onPrimary = texto sobre o botão principal).
  const scheme = ColorScheme.light(
    primary: AppColors.acaoBarro,
    onPrimary: AppColors.textoInverso,
    secondary: AppColors.textoBarro,
    onSecondary: AppColors.textoInverso,
    surface: AppColors.fundoSuperficie,
    onSurface: AppColors.textoPrincipal,
    onSurfaceVariant: AppColors.textoSecundario,
    outline: AppColors.bordaForte,
    outlineVariant: AppColors.bordaSuave,
    error: AppColors.estadoErro,
    onError: AppColors.textoInverso,
    errorContainer: AppColors.estadoErroFundo,
    onErrorContainer: AppColors.estadoErro,
    primaryContainer: AppColors.fundoPessego,
    onPrimaryContainer: AppColors.textoBarro,
  );

  final textTheme = _buildTextTheme(useWebFonts);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  const buttonSize = Size(64, 48);

  // Uma função dentro de outra: evita repetir a mesma borda cinco vezes.
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: width),
  );

  // ThemeData é o objeto que o MaterialApp recebe.
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.fundoCreme,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.fundoMenu,
      foregroundColor: AppColors.textoInverso,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: AppColors.textoInverso,
      ),
    ),
    // Campos: fundo claro, borda castanha, 12 px de raio (altura ~52).
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.fundoSuperficie,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: textTheme.bodyLarge?.copyWith(
        color: AppColors.textoSecundario,
      ),
      border: border(AppColors.bordaForte, 1),
      enabledBorder: border(AppColors.bordaForte, 1),
      focusedBorder: border(AppColors.acaoBarro, 2),
      errorBorder: border(AppColors.estadoErro, 1),
      focusedErrorBorder: border(AppColors.estadoErro, 2),
      errorStyle: textTheme.bodyMedium?.copyWith(color: AppColors.estadoErro),
      helperStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.textoSecundario,
      ),
    ),
    // Botão primário: cheio, cor de barro.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: shape,
        backgroundColor: AppColors.acaoBarro,
        foregroundColor: AppColors.textoInverso,
        textStyle: textTheme.labelLarge,
      ),
    ),
    // Botão secundário: contorno de 2 px em barro, fundo claro.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: shape,
        backgroundColor: AppColors.fundoSuperficie,
        foregroundColor: AppColors.textoBarro,
        side: const BorderSide(color: AppColors.acaoBarro, width: 2),
        textStyle: textTheme.labelLarge,
      ),
    ),
    // Botão de texto (ligações).
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: buttonSize,
        shape: shape,
        foregroundColor: AppColors.textoBarro,
        textStyle: textTheme.labelLarge,
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      // O valor depende do estado do widget: aqui a cor muda se a caixa estiver
      // marcada.
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.acaoBarro
            : AppColors.fundoSuperficie,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.textoInverso),
      side: const BorderSide(color: AppColors.bordaForte, width: 2),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.fundoMenu,
      contentTextStyle: textTheme.bodyLarge?.copyWith(
        color: AppColors.textoInverso,
      ),
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.bordaSuave),
  );
}

// `height` no Flutter é um multiplicador do tamanho da letra. O Figma dá a
// altura de linha em píxeis, por isso dividimos: lineHeight / size.
/// Estilos de texto do guia de estilo:
/// Título/Grande (Lora 32), Corpo (16), Pequeno (14), com variantes fortes.
TextTheme _buildTextTheme(bool useWebFonts) {
  TextStyle body(double size, FontWeight weight, double lineHeight) {
    final base = TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: lineHeight / size,
      color: AppColors.textoPrincipal,
    );
    return useWebFonts
        ? GoogleFonts.atkinsonHyperlegible(textStyle: base)
        : base;
  }

  TextStyle title(double size, double lineHeight) {
    final base = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: lineHeight / size,
      color: AppColors.textoPrincipal,
    );
    return useWebFonts ? GoogleFonts.lora(textStyle: base) : base;
  }

  return TextTheme(
    headlineMedium: title(32, 40), // Título/Grande
    headlineSmall: title(26, 34), // Título/Médio (smartphone)
    titleLarge: title(22, 28), // títulos de secção
    bodyLarge: body(16, FontWeight.w400, 24), // Corpo/Normal
    bodyMedium: body(14, FontWeight.w400, 20), // Pequeno/Normal
    labelLarge: body(16, FontWeight.w700, 24), // Corpo/Forte
    labelMedium: body(14, FontWeight.w700, 20), // Pequeno/Forte
  );
}
