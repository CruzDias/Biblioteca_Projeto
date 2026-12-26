// =============================================================================
// AppShell — a "moldura" das páginas depois do login (Figma: "Navbar lateral")
// =============================================================================
//
// Desenha o menu lateral castanho (computador) à esquerda e o conteúdo da
// página à direita. Em ecrãs estreitos o menu passa para uma gaveta (Drawer)
// aberta por um botão na barra do topo.
//
// O menu depende de quem entrou (como no Figma):
//   - Bibliotecário: Painel, Adicionar, Pesquisa, Leitores, Denúncias, Perfil.
//   - Leitor: Início, Pesquisa, Autores, Empréstimos, Reservas, Perfil.
// Por agora só "Leitores" e "Perfil" existem; os outros mostram "disponível
// em breve" até serem implementados nos WP seguintes.
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../theme/app_colors.dart';
import 'app_logo.dart';

/// Um item do menu lateral.
class _NavItem {
  const _NavItem(this.label, this.icon, {this.route});

  final String label;
  final IconData icon;

  /// Endereço da página; `null` enquanto ainda não existe.
  final String? route;
}

/// Menu do bibliotecário.
const _librarianItems = [
  _NavItem('Painel', Icons.home_outlined),
  _NavItem('Adicionar', Icons.add),
  _NavItem('Pesquisa', Icons.search),
  _NavItem('Leitores', Icons.people_outline, route: '/leitores'),
  _NavItem('Denúncias', Icons.flag_outlined),
  _NavItem('Perfil', Icons.person_outline, route: '/perfil'),
];

/// Menu do leitor.
const _readerItems = [
  _NavItem('Início', Icons.home_outlined, route: '/inicio'),
  _NavItem('Pesquisa', Icons.search),
  _NavItem('Autores', Icons.people_outline),
  _NavItem('Empréstimos', Icons.menu_book_outlined),
  _NavItem('Reservas', Icons.bookmark_border),
  _NavItem('Perfil', Icons.person_outline, route: '/perfil'),
];

/// Menu inferior do leitor no smartphone (Figma): três separadores.
const _readerBottomItems = [
  _NavItem('Início', Icons.home_outlined, route: '/inicio'),
  _NavItem('Pesquisa', Icons.search),
  _NavItem('Perfil', Icons.person_outline, route: '/perfil'),
];

/// Menu inferior do bibliotecário no smartphone (Figma). A lista de leitores
/// vive no separador "Pesquisa" (no Figma é o que aparece selecionado).
const _librarianBottomItems = [
  _NavItem('Início', Icons.home_outlined),
  _NavItem('Adicionar', Icons.add),
  _NavItem('Pesquisa', Icons.search, route: '/leitores'),
  _NavItem('Perfil', Icons.person_outline, route: '/perfil'),
];

// Cada página entrega o seu conteúdo em `child`; o menu é igual para todas.
// Assim não se repete o código do menu.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.title,
    required this.selected,
    required this.child,
  });

  /// Título mostrado na barra do topo em ecrãs estreitos.
  final String title;

  /// Nome do item de menu da página atual (ex.: "Leitores").
  final String selected;

  /// Conteúdo da página.
  final Widget child;

  /// A partir desta largura mostramos o menu fixo à esquerda.
  static const double wideBreakpoint = 1000;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder diz quanto espaço há (`constraints`), para escolher o desenho
    // de computador ou o de ecrã estreito. A isto chama-se design responsivo.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= wideBreakpoint) {
          // COMPUTADOR: menu fixo (248 px) + conteúdo.
          return Scaffold(
            body: Row(
              // `stretch` estica o conteúdo até ao fundo. Sem isto, uma página curta
              // aparecia centrada na vertical em vez de ficar no topo.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: 248, child: _NavPanel(selected: selected)),
                // Expanded ocupa todo o espaço que sobra na linha (Row).
                Expanded(child: child),
              ],
            ),
          );
        }
        // SMARTPHONE (Figma): sem barra no topo; o menu fica em baixo.
        // `SafeArea(bottom: false)` evita o entalhe/relógio em cima; a barra
        // de baixo trata do seu próprio espaço.
        return Scaffold(
          body: SafeArea(bottom: false, child: child),
          bottomNavigationBar: _BottomNav(selected: selected),
        );
      },
    );
  }
}

/// A barra de menu de baixo (Figma "Navbar inferior"): 84 px de altura, fundo
/// claro e uma linha fina por cima. Cada item é um ícone com um "realce" cor
/// de pêssego quando está ativo, e o nome por baixo.
class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    final isLibrarian = context.select(
      (AuthBloc bloc) => bloc.state.user?.isLibrarian ?? false,
    );
    final items = isLibrarian ? _librarianBottomItems : _readerBottomItems;
    // A página dos leitores (bibliotecário) conta como o separador "Pesquisa".
    final active = isLibrarian && selected == 'Leitores'
        ? 'Pesquisa'
        : selected;

    return Material(
      color: AppColors.fundoSuperficie,
      // `SafeArea` deixa espaço para a barra de gestos do telemóvel.
      child: SafeArea(
        top: false,
        child: Container(
          height: 84,
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.bordaSuave)),
          ),
          child: Row(
            children: [
              for (final item in items)
                // `Expanded` reparte a largura por igual entre os itens.
                Expanded(
                  child: _BottomNavItem(
                    item: item,
                    active: item.label == active,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({required this.item, required this.active});

  final _NavItem item;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.textoBarro : AppColors.textoSecundario;
    return Semantics(
      button: true,
      selected: active,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          final route = item.route;
          if (route != null) {
            context.go(route);
          } else {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text('${item.label}: disponível em breve.')),
              );
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // O "realce": uma pastilha de 64 x 32 atrás do ícone ativo.
            Container(
              width: 64,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppColors.fundoPessego : null,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(item.icon, color: color, size: 24),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// O painel castanho com o logótipo, os itens e o botão "Sair".
class _NavPanel extends StatelessWidget {
  const _NavPanel({required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    // `context.select` lê só uma parte do estado do AuthBloc e redesenha este
    // widget apenas quando essa parte muda. `??` = "se for null, usa isto".
    final isLibrarian = context.select(
      (AuthBloc bloc) => bloc.state.user?.isLibrarian ?? false,
    );
    return Material(
      color: AppColors.fundoMenu,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 12),
                child: AppLogo(size: 56),
              ),
              const SizedBox(height: 28),
              // Um `for` dentro da lista de widgets: cria uma linha por cada item do menu.
              for (final item in isLibrarian ? _librarianItems : _readerItems)
                _NavTile(
                  label: item.label,
                  icon: item.icon,
                  active: item.label == selected,
                  onTap: () {
                    final route = item.route;
                    if (route != null) {
                      context.go(route);
                    } else {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              '${item.label}: disponível em breve.',
                            ),
                          ),
                        );
                    }
                  },
                ),
              // Spacer empurra o botão "Sair" para o fundo.
              const Spacer(),
              _NavTile(
                label: 'Sair',
                icon: Icons.logout,
                active: false,
                // Enviamos o evento ao AuthBloc; ele termina a sessão e o
                // router leva-nos de volta ao login.
                onTap: () =>
                    context.read<AuthBloc>().add(const AuthLogoutRequested()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Uma linha do menu: ícone + texto, 52 px de altura, cantos de 12 px.
/// O item ativo tem fundo mais claro e texto creme.
class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.textoInverso : AppColors.textoMenu;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: active ? AppColors.fundoMenuAtivo : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        // InkWell torna a área clicável e mostra o efeito de toque.
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(width: 14),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
