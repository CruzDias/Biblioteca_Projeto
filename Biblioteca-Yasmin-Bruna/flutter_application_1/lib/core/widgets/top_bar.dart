// =============================================================================
// top_bar.dart — a barra do topo dos ecrãs de computador
// =============================================================================
// No Figma (computador) todas as páginas começam com a mesma barra: a caixa de
// pesquisa à esquerda e, à direita, o nome e o avatar de quem tem sessão
// iniciada. No smartphone esta barra não existe (o menu fica em baixo).
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import 'user_avatar.dart';

class AppTopBar extends StatelessWidget {
  const AppTopBar({super.key, this.search});

  /// A caixa de pesquisa. Se for `null`, aparece a pesquisa do catálogo, que
  /// ainda não existe: ao carregar em Enter avisa "disponível em breve".
  final Widget? search;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLibrarian = context.select(
      (AuthBloc bloc) => bloc.state.user?.isLibrarian ?? false,
    );
    // `context.select` lê só o utilizador do AuthBloc: a barra só é
    // redesenhada se o utilizador mudar.
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    final name = user == null
        ? ''
        : (user.nome.isEmpty ? user.email : user.nome);

    // `SizedBox(width: infinity)` obriga a barra a ocupar a largura toda
    // disponível (sem isto, dentro de uma `Column` ela encolhia ao conteúdo).
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: [
          // Pesquisa com no máximo 520 px de largura (Figma). `Expanded` +
          // `Align` fazem a pesquisa ficar à esquerda e empurram o utilizador
          // para a direita.
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: search ?? _CatalogSearch(isLibrarian: isLibrarian),
              ),
            ),
          ),
          if (user != null) ...[
            // Largura máxima em vez de `Flexible`: um `Flexible` dividia o
            // espaço livre com a pesquisa e o nome ficava a meio da barra.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge,
              ),
            ),
            const SizedBox(width: 12),
            UserAvatar(name: name),
          ],
        ],
      ),
    );
  }
}

/// Pesquisa do catálogo (livros, autores, géneros). Ainda sem resultados.
class _CatalogSearch extends StatelessWidget {
  const _CatalogSearch({required this.isLibrarian});

  final bool isLibrarian;

  @override
  Widget build(BuildContext context) {
    return TextField(
      textInputAction: TextInputAction.search,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: isLibrarian
            ? 'Pesquisar livro ou leitor'
            : 'Pesquisar título, autor ou género',
      ),
      onSubmitted: (_) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Pesquisa: disponível em breve.')),
          );
      },
    );
  }
}
