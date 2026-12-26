// =============================================================================
// AuthLayout — estrutura visual partilhada pelo LOGIN e pelo REGISTO
// =============================================================================
//
// Não é uma página: é um "molde" que as duas páginas usam para terem o mesmo
// aspeto (Figma: ecrãs "Entrar" e "Criar conta").
//
//   - Ecrã LARGO (computador, >= 900 px): dois lados.
//       Esquerda (620/1440): painel castanho escuro com o logótipo e o
//                            lema "Uma biblioteca para todos".
//       Direita  (820/1440): fundo creme com o formulário (420 px de largura).
//   - Ecrã ESTREITO (telemóvel): só o formulário, com o logótipo no topo.
// =============================================================================

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_logo.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.title, required this.child});

  /// Título grande do formulário (ex.: "Entrar").
  final String title;

  /// O formulário em si, fornecido por cada página.
  final Widget child;

  /// Largura (em pixéis) a partir da qual mostramos o painel da marca.
  static const double wideBreakpoint = 900;

  // `context` diz onde o widget está na árvore; é por ele que se chega ao tema.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      // `LayoutBuilder` diz-nos a largura disponível agora.
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= wideBreakpoint;

          // O lado do formulário. `SingleChildScrollView` deixa rolar se o
          // ecrã for baixo; `ConstrainedBox` limita a largura a 420 px.
          final form = Align(
            // Computador: formulário ao centro. Smartphone (Figma): começa no
            // topo, com o logótipo centrado.
            alignment: wide ? Alignment.center : Alignment.topCenter,
            child: SingleChildScrollView(
              padding: wide
                  ? const EdgeInsets.all(24)
                  : const EdgeInsets.fromLTRB(16, 56, 16, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Em ecrã estreito não há painel da marca: o logótipo
                    // aparece em cima do formulário.
                    if (!wide) ...[
                      const Center(child: AppLogo(size: 80)),
                      const SizedBox(height: 32),
                    ],
                    // `header: true` marca isto como título para leitores de
                    // ecrã (acessibilidade).
                    Semantics(
                      header: true,
                      child: Text(title, style: theme.textTheme.headlineMedium),
                    ),
                    const SizedBox(height: 18),
                    child,
                  ],
                ),
              ),
            ),
          );

          if (!wide) return SafeArea(child: form);

          // `Expanded(flex: ...)` reparte a largura em proporção: 620 para 820.
          // Largo: painel da marca (620) + formulário (820), como no Figma.
          return Row(
            children: [
              const Expanded(flex: 620, child: _BrandPanel()),
              Expanded(
                flex: 820,
                child: ColoredBox(color: AppColors.fundoCreme, child: form),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// O painel castanho da esquerda (só aparece em ecrãs largos).
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: AppColors.fundoMenu,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppLogo(size: 120),
          const SizedBox(height: 28),
          Text(
            'Uma biblioteca para todos',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.textoInverso,
            ),
          ),
        ],
      ),
    );
  }
}
