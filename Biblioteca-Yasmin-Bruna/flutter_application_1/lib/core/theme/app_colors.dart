// =============================================================================
// app_colors.dart — as cores, num só sítio
// =============================================================================
// Se o desenho mudar uma cor, muda-se aqui e toda a app acompanha.
// `Color(0xFFA5512F)`: 0x = número em hexadecimal, FF = opaco, e o resto é o
// código da cor (o mesmo que aparece no Figma como #A5512F).
// =============================================================================

import 'package:material_ui/material_ui.dart';

/// Cores do guia de estilo do Figma ("Biblioteca - Mockup e guia de estilo").
///
/// Os nomes seguem as variáveis do Figma (em português), para ser fácil
/// comparar o código com o desenho. Tons de barro/castanho pouco saturados
/// sobre um fundo creme.
class AppColors {
  AppColors._();

  // Fundos
  static const fundoCreme = Color(0xFFFAF4EA); // fundo geral das páginas
  static const fundoSuperficie = Color(0xFFFFFCF7); // cartões e campos
  static const fundoPessego = Color(0xFFF5DDC8); // avatares e etiquetas
  static const fundoAreia = Color(0xFFF0E4D3); // etiquetas neutras e esqueletos
  static const fundoMenu = Color(0xFF3D2B20); // menu lateral e painel da marca
  static const fundoMenuAtivo = Color(0xFF5A4030); // item de menu selecionado

  // Textos
  static const textoPrincipal = Color(0xFF3B2A20);
  static const textoSecundario = Color(0xFF6B5344);
  static const textoInverso = Color(0xFFFDF6EC); // sobre fundos escuros
  static const textoMenu = Color(0xFFDCC8B3); // itens de menu inativos
  static const textoBarro = Color(0xFF96482A); // texto de ligações/botões

  // Ação e bordas
  static const acaoBarro = Color(0xFFA5512F); // botão principal
  static const bordaForte = Color(0xFF9A7F68); // campos de texto
  static const bordaSuave = Color(0xFFE0CFB8); // cartões

  // Estados
  static const estadoErro = Color(0xFF9A3024);
  static const estadoErroFundo = Color(0xFFF7DBD2);
  static const estadoOk = Color(0xFF566033);
  static const estadoOkFundo = Color(0xFFE7E8D2);
}
