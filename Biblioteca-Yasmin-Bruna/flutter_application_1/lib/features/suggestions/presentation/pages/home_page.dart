// =============================================================================
// PÁGINA "INÍCIO" DO LEITOR — WP#1 (RF-04: sugestões pelos interesses)
// =============================================================================
//
// Segue o ecrã "Início" do Figma, de cima para baixo:
//   1. Saudação ("Bom dia, Helena") e a data de hoje;
//   2. Empréstimos e Reservas;
//   3. Recomendações (RF-04): um livro em destaque + mais livros ao lado;
//   4. Autores.
//
// O que já tem dados reais: a saudação, as recomendações e os autores.
// Empréstimos e Reservas só ganham dados nos WP seguintes; por agora mostram
// um aviso a dizer que ainda não há nada (o cartão final fica para esses WP).
//
// Enquanto os dados carregam aparece um ESQUELETO (manchas com a forma do
// conteúdo), em vez de uma rodinha a girar. Ver core/widgets/skeleton.dart.
//
// Os livros ainda não têm capa nem classificação na base de dados, por isso
// a capa é um desenho simples e, em vez das estrelas, mostramos a etiqueta
// "Disponível" / "Sem exemplares livres" (que era o critério do RF-04).
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/top_bar.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../profile/domain/profile_repository.dart';
import '../../domain/author_summary.dart';
import '../../domain/book_suggestion.dart';
import '../../domain/suggestions_repository.dart';
import '../cubit/suggestions_cubit.dart';

/// Cria o Cubit (que logo pede os dados) e desenha a moldura com o menu.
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
    final wide = MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;
    final side = wide ? 40.0 : 16.0;
    final name = context.select((AuthBloc bloc) => bloc.state.user?.nome ?? '');
    // Espaço entre secções: 32 px no computador, 24 px no smartphone.
    final gap = SizedBox(height: wide ? 32 : 24);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(side, 28, side, 40),
      // `Align` + `ConstrainedBox`: no computador o conteúdo não estica
      // demasiado; no smartphone ocupa a largura toda.
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          // Figma (computador): conteúdo com 1112 px de largura no máximo.
          constraints: const BoxConstraints(maxWidth: 1112),
          child: BlocBuilder<SuggestionsCubit, SuggestionsState>(
            builder: (context, state) {
              final loading = state.status == SuggestionsStatus.loading;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Computador: barra com a pesquisa e o utilizador no topo.
                  if (wide) ...[const AppTopBar(), const SizedBox(height: 32)],
                  _Greeting(name: name, wide: wide),
                  gap,
                  if (loading)
                    const _HomeSkeleton()
                  else ...[
                    _Section(
                      title: 'Empréstimos',
                      linkLabel: 'Ver todos',
                      child: const _EmptyCard(
                        'Não tem empréstimos ativos neste momento.',
                      ),
                    ),
                    gap,
                    _Section(
                      title: 'Reservas',
                      linkLabel: 'Ver todas',
                      child: const _EmptyCard('Não tem reservas.'),
                    ),
                    gap,
                    _Section(
                      title: 'Recomendações',
                      linkLabel: 'Ver mais',
                      gap: 20,
                      child: _Recommendations(state: state, wide: wide),
                    ),
                    if (state.authors.isNotEmpty) ...[
                      gap,
                      _Section(
                        title: 'Autores',
                        linkLabel: 'Ver todos',
                        child: _AuthorsRow(
                          authors: state.authors,
                          spacing: wide ? 30 : 16,
                        ),
                      ),
                    ],
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Saudação
// -----------------------------------------------------------------------------

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name, required this.wide});

  final String name;
  final bool wide;

  static const _weekdays = [
    'Segunda-feira',
    'Terça-feira',
    'Quarta-feira',
    'Quinta-feira',
    'Sexta-feira',
    'Sábado',
    'Domingo',
  ];
  static const _months = [
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  /// "Bom dia" até às 12h, "Boa tarde" até às 20h, depois "Boa noite".
  static String _salutation(int hour) {
    if (hour < 12) return 'Bom dia';
    if (hour < 20) return 'Boa tarde';
    return 'Boa noite';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    // Só o primeiro nome: "Helena Matos" -> "Helena".
    final first = name.trim().split(RegExp(r'\s+')).first;
    final title = first.isEmpty
        ? _salutation(now.hour)
        : '${_salutation(now.hour)}, $first';
    // `weekday` vai de 1 (segunda) a 7 (domingo), por isso o `- 1`.
    final date =
        '${_weekdays[now.weekday - 1]}, ${now.day} de ${_months[now.month - 1]}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: wide
                ? theme.textTheme.headlineMedium
                : theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          date,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.textoSecundario,
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Secção: título à esquerda, ligação "Ver todos >" à direita
// -----------------------------------------------------------------------------

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.linkLabel,
    required this.child,
    this.gap = 12,
  });

  final String title;
  final String linkLabel;
  final Widget child;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.titleLarge),
            ),
            // As páginas de destino ainda não existem: avisamos em vez de
            // deixar o toque sem resposta.
            TextButton(
              onPressed: () => _soon(context, title),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(linkLabel),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, size: 24),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: gap),
        child,
      ],
    );
  }
}

void _soon(BuildContext context, String what) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$what: disponível em breve.')));
}

/// Cartão com uma frase, para secções ainda sem dados.
class _EmptyCard extends StatelessWidget {
  const _EmptyCard(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.fundoSuperficie,
        border: Border.all(color: AppColors.bordaSuave),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: AppColors.textoSecundario),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Recomendações (RF-04)
// -----------------------------------------------------------------------------

class _Recommendations extends StatelessWidget {
  const _Recommendations({required this.state, required this.wide});

  final SuggestionsState state;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      // O esqueleto trata do estado "loading" na página; aqui nunca chega.
      case SuggestionsStatus.loading:
        return const SizedBox.shrink();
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _EmptyCard(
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
          return const _EmptyCard(
            'Ainda não há livros nos géneros que escolheu. '
            'Volte a ver mais tarde.',
          );
        }
        // Computador (Figma): 3 destaques lado a lado e depois até 6 livros.
        // Smartphone: 1 destaque e os outros numa lista que desliza.
        final featuredCount = wide ? 3 : 1;
        final featured = state.books.take(featuredCount).toList();
        final others = state.books.skip(featuredCount).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (wide)
              // `Row` + `Expanded`: cada destaque ocupa a mesma largura. Os
              // espaços vazios (se houver menos de 3) mantêm o tamanho.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < featuredCount; i++) ...[
                    if (i > 0) const SizedBox(width: 20),
                    Expanded(
                      child: i < featured.length
                          ? _FeaturedCard(book: featured[i])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              )
            else
              _FeaturedCard(book: featured.first),
            if (others.isNotEmpty && wide) ...[
              const SizedBox(height: 20),
              Wrap(
                spacing: 44,
                runSpacing: 24,
                children: [for (final b in others.take(6)) _BookTile(book: b)],
              ),
            ] else if (others.isNotEmpty) ...[
              const SizedBox(height: 20),
              // Lista que se desliza para o lado (como no Figma).
              SizedBox(
                height: 364,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: others.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 16),
                  itemBuilder: (_, i) => _BookTile(book: others[i]),
                ),
              ),
            ],
          ],
        );
    }
  }
}

/// A capa do livro. Ainda não há imagens na base de dados, por isso é um
/// retângulo cor de pêssego com o ícone de um livro.
class _Cover extends StatelessWidget {
  const _Cover({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.fundoPessego,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        Icons.menu_book_outlined,
        size: width / 3,
        color: AppColors.textoBarro,
      ),
    );
  }
}

/// O livro em destaque: cartão cor de barro com a capa e o motivo da sugestão.
class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.book});

  final BookSuggestion book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const onClay = AppColors.textoInverso;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.acaoBarro,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const _Cover(width: 108, height: 162),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.titulo,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: onClay,
                    fontSize: 17, // Figma: Título/Cartão
                  ),
                ),
                const SizedBox(height: 8),
                if (book.autores.isNotEmpty)
                  Text(
                    book.autores.join(', '),
                    style: theme.textTheme.bodyMedium?.copyWith(color: onClay),
                  ),
                const SizedBox(height: 8),
                _AvailabilityTag(book: book, onClay: true),
                const SizedBox(height: 8),
                Text(
                  'Porque gosta de ${book.genero}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: onClay),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Um livro da lista de "mais recomendações": capa grande, título e autor.
class _BookTile extends StatelessWidget {
  const _BookTile({required this.book});

  final BookSuggestion book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 148,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Cover(width: 148, height: 222),
          const SizedBox(height: 8),
          Text(
            book.titulo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge,
          ),
          if (book.autores.isNotEmpty)
            Text(
              book.autores.join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textoSecundario,
              ),
            ),
          const SizedBox(height: 6),
          _AvailabilityTag(book: book),
        ],
      ),
    );
  }
}

/// Etiqueta: verde quando se pode levar, pêssego quando não.
class _AvailabilityTag extends StatelessWidget {
  const _AvailabilityTag({required this.book, this.onClay = false});

  final BookSuggestion book;

  /// Verdadeiro sobre o fundo cor de barro (o cartão em destaque).
  final bool onClay;

  @override
  Widget build(BuildContext context) {
    final ok = book.disponivel;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ok ? AppColors.estadoOkFundo : AppColors.fundoPessego,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        ok ? 'Disponível' : 'Sem exemplares livres',
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: ok ? AppColors.estadoOk : AppColors.textoBarro),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Autores
// -----------------------------------------------------------------------------

class _AuthorsRow extends StatelessWidget {
  const _AuthorsRow({required this.authors, required this.spacing});

  final List<AuthorSummary> authors;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: authors.length,
        separatorBuilder: (_, _) => SizedBox(width: spacing),
        itemBuilder: (_, i) {
          final author = authors[i];
          return SizedBox(
            width: 132,
            child: Column(
              children: [
                // Ainda não há fotografias de autores: usamos as iniciais.
                UserAvatar(name: author.nome, size: 96),
                const SizedBox(height: 8),
                Text(
                  author.nome,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge,
                ),
                Text(
                  author.livros == 1 ? '1 livro' : '${author.livros} livros',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textoSecundario,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Esqueleto: a forma da página enquanto os dados não chegam
// -----------------------------------------------------------------------------

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  /// Cabeçalho de secção: título à esquerda, ligação à direita.
  Widget _header() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SkeletonBox(width: 150, height: 24),
        SkeletonBox(width: 70, height: 18),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(),
          const SizedBox(height: 2),
          const SkeletonCard(child: SkeletonBox(height: 20)),
          const SizedBox(height: 24),
          _header(),
          const SizedBox(height: 2),
          const SkeletonCard(child: SkeletonBox(height: 20)),
          const SizedBox(height: 24),
          _header(),
          const SizedBox(height: 8),
          const SkeletonBox(height: 196, radius: 16),
          const SizedBox(height: 20),
          const Row(
            children: [
              SkeletonBox(width: 148, height: 222, radius: 6),
              SizedBox(width: 16),
              SkeletonBox(width: 148, height: 222, radius: 6),
            ],
          ),
          const SizedBox(height: 24),
          _header(),
          const SizedBox(height: 4),
          const Row(
            children: [
              Column(
                children: [
                  SkeletonBox(width: 96, height: 96, circle: true),
                  SizedBox(height: 8),
                  SkeletonBox(width: 90, height: 16),
                ],
              ),
              SizedBox(width: 36),
              Column(
                children: [
                  SkeletonBox(width: 96, height: 96, circle: true),
                  SizedBox(height: 8),
                  SkeletonBox(width: 90, height: 16),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
