// =============================================================================
// PÁGINA "INÍCIO" DO LEITOR — WP#1, RF-04 (sugestões pelos interesses)
// =============================================================================
//
// Mostra livros dos géneros que o leitor escolheu no Perfil.
//
// Os três casos do ecrã:
//   - tem interesses e há livros  -> lista de cartões;
//   - tem interesses mas não há   -> aviso a dizer que ainda não há livros;
//   - não tem interesses          -> convite para os escolher no Perfil.
//
// Os livros sem exemplares livres também aparecem (marcados), mas depois dos
// que se podem levar já. Isto era "a clarificar" no requisito.
//
// Nota: o Início completo do Figma (saudação, empréstimos, reservas, autores)
// fica para depois dos WP seguintes. Por agora é só este RF-04.
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../profile/domain/profile_repository.dart';
import '../../domain/book_suggestion.dart';
import '../../domain/suggestions_repository.dart';
import '../cubit/suggestions_cubit.dart';

/// Cria o Cubit (que logo pede as sugestões) e desenha a moldura com o menu.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SuggestionsCubit(
        context.read<ProfileRepository>(),
        context.read<SuggestionsRepository>(),
      )..load(),
      child: const AppShell(
        title: 'Início',
        selected: 'Início',
        child: _HomeView(),
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;
    final side = wide ? 40.0 : 16.0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(side, 28, side, 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Sugestões para si',
              // No smartphone o título é mais pequeno (Figma: 26 px).
              style: wide
                  ? theme.textTheme.headlineMedium
                  : theme.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Livros dos géneros que escolheu no seu perfil.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.textoSecundario,
            ),
          ),
          const SizedBox(height: 32),
          BlocBuilder<SuggestionsCubit, SuggestionsState>(
            builder: (context, state) => _content(context, state),
          ),
        ],
      ),
    );
  }

  /// Escolhe o que mostrar conforme o estado do Cubit.
  Widget _content(BuildContext context, SuggestionsState state) {
    switch (state.status) {
      case SuggestionsStatus.loading:
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(),
          ),
        );
      case SuggestionsStatus.failure:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.message ?? 'Ocorreu um erro.'),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.read<SuggestionsCubit>().load(),
              child: const Text('Tentar novamente'),
            ),
          ],
        );
      case SuggestionsStatus.noInterests:
        // Critério de aceitação: sem interesses, pedir ao leitor que os escolha.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ainda não escolheu interesses. Escolha os géneros de que '
              'gosta para receber sugestões.',
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.go(AppRoutes.profile),
              child: const Text('Escolher interesses'),
            ),
          ],
        );
      case SuggestionsStatus.ready:
        if (state.books.isEmpty) {
          return const Text(
            'Ainda não há livros nos géneros que escolheu. '
            'Volte a ver mais tarde.',
          );
        }
        return Column(
          children: [for (final book in state.books) _BookCard(book: book)],
        );
    }
  }
}

/// Um livro sugerido: título, autores e género, mais a etiqueta de estado.
class _BookCard extends StatelessWidget {
  const _BookCard({required this.book});

  final BookSuggestion book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final byline = [
      if (book.autores.isNotEmpty) book.autores.join(', '),
      book.genero,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.fundoSuperficie,
          border: Border.all(color: AppColors.bordaSuave),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.titulo, style: theme.textTheme.labelLarge),
                  const SizedBox(height: 2),
                  Text(
                    byline,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Etiqueta: verde quando se pode levar, pêssego quando não.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: book.disponivel
                    ? AppColors.estadoOkFundo
                    : AppColors.fundoPessego,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                book.disponivel ? 'Disponível' : 'Sem exemplares livres',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: book.disponivel
                      ? AppColors.estadoOk
                      : AppColors.textoBarro,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
