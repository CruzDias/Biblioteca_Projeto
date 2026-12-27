// =============================================================================
// PÁGINA DE LEITORES (vista do bibliotecário) — WP#1, RF-02 e RF-03
// Figma: ecrãs "Leitores" e "Detalhe do leitor"
// =============================================================================
//
// O que faz:
//   - Pesquisa leitores por nome, telemóvel, email
//     ou número de leitor.
//   - "Ver detalhe" abre a ficha do leitor (e "Voltar" regressa à lista).
//
// Como funciona (o "caminho" dos dados):
//
//   1. O utilizador escreve na caixa de pesquisa.
//   2. Esperamos 400 ms sem escrever (debounce) para não fazer um pedido por
//      cada letra.
//   3. A página chama `ReadersCubit.search(texto)`.
//   4. O Cubit pede ao `ReadersRepository` (que fala com o Supabase) a lista.
//   5. O Cubit emite um novo estado (a carregar / sucesso / erro).
//   6. O `BlocBuilder` reconstrói o ecrã conforme o estado. Se houver um
//      leitor selecionado (`state.selected`), mostra a ficha em vez da lista.
//
// Quem pode ver esta página? Só bibliotecários (o router redireciona os
// leitores). A proteção a sério está na base de dados (RLS): mesmo que
// alguém chegasse aqui, o Supabase não devolvia dados.
//
// Estrutura do ecrã (computador): menu lateral (AppShell) + conteúdo com
//   barra do topo (pesquisa + nome do utilizador) / título / lista ou ficha.
// =============================================================================

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/reader.dart';
import '../../domain/readers_repository.dart';
import '../cubit/readers_cubit.dart';

/// Escreve o número de leitor com 4 dígitos (ex.: 877 -> "0877"), como no
/// Figma. Se não houver número, mostra "—".
String formatReaderNumber(int? number) =>
    number == null ? '—' : number.toString().padLeft(4, '0');

/// Ponto de entrada da página. A sua única tarefa é criar o [ReadersCubit]
/// e disponibilizá-lo aos widgets que estão por baixo (`BlocProvider`).
class ReadersPage extends StatelessWidget {
  const ReadersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // `context.read<ReadersRepository>()` vai buscar o repositório que foi
      // registado em `app.dart`. `..search('')` faz logo a primeira pesquisa
      // (texto vazio = os primeiros leitores por ordem alfabética).
      create: (context) =>
          ReadersCubit(context.read<ReadersRepository>())..search(''),
      child: const AppShell(
        title: 'Leitores',
        selected: 'Leitores',
        child: _ReadersView(),
      ),
    );
  }
}

/// O corpo da página. É um `StatefulWidget` porque precisa de guardar o
/// controlador da caixa de pesquisa e o temporizador do debounce.
class _ReadersView extends StatefulWidget {
  const _ReadersView();

  @override
  State<_ReadersView> createState() => _ReadersViewState();
}

class _ReadersViewState extends State<_ReadersView> {
  /// Tempo de espera depois de a pessoa parar de escrever.
  static const Duration _debounce = Duration(milliseconds: 400);

  final _searchController = TextEditingController();
  Timer? _timer;

  @override
  void dispose() {
    // Libertar o que criámos, para não ficar memória presa.
    _timer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Chamado a cada letra escrita. Cancela o temporizador anterior e começa
  /// outro: a pesquisa só corre se a pessoa estiver 400 ms sem escrever.
  void _onQueryChanged(String value) {
    _timer?.cancel();
    _timer = Timer(_debounce, () {
      // `mounted` evita usar o contexto se a página já foi fechada.
      if (!mounted) return;
      final cubit = context.read<ReadersCubit>();
      // Pesquisar volta sempre à lista (fecha a ficha aberta, se houver).
      cubit.clearSelection();
      cubit.search(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Em ecrã largo a página tem 40 px de margem; em estreito, 16 px.
    final wide = MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(wide ? 40 : 16, 28, wide ? 40 : 16, 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Computador: barra do topo com a pesquisa. Smartphone (Figma): a
          // pesquisa aparece por baixo do título, mais abaixo.
          if (wide) ...[
            _TopBar(controller: _searchController, onChanged: _onQueryChanged),
            const SizedBox(height: 32),
          ],

          // O `BlocBuilder` "escuta" o Cubit: sempre que o estado muda, esta
          // parte do ecrã é desenhada outra vez.
          BlocBuilder<ReadersCubit, ReadersState>(
            builder: (context, state) {
              final selected = state.selected;
              // Há um leitor escolhido: mostra a ficha (ecrã "Detalhe do
              // leitor") em vez da lista.
              if (selected != null) {
                return _ReaderDetailView(reader: selected);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Leitores',
                      style: wide
                          ? theme.textTheme.headlineMedium
                          : theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pesquise por nome, telemóvel, email ou número de leitor.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.textoSecundario,
                    ),
                  ),
                  if (wide)
                    const SizedBox(height: 32)
                  else ...[
                    const SizedBox(height: 24),
                    _SearchField(
                      controller: _searchController,
                      onChanged: _onQueryChanged,
                    ),
                    const SizedBox(height: 24),
                  ],
                  _buildList(context, state),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Escolhe o que mostrar na zona da lista, conforme o estado do Cubit.
  Widget _buildList(BuildContext context, ReadersState state) {
    switch (state.status) {
      case ReadersStatus.initial:
      case ReadersStatus.loading:
        // A carregar. Se já havia resultados anteriores, mantém-nos visíveis
        // (evita a lista "piscar" a cada pesquisa).
        if (state.readers.isEmpty) {
          return const _ReadersSkeleton();
        }
        return _ReadersList(readers: state.readers);

      // No `switch` sobre um enum, o Dart obriga a tratar todos os casos.
      case ReadersStatus.failure:
        // Deu erro (ex.: sem rede): mensagem + botão para tentar outra vez.
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(state.errorMessage ?? 'Ocorreu um erro.'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () =>
                    context.read<ReadersCubit>().search(state.query),
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        );

      case ReadersStatus.success:
        if (state.readers.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text('Nenhum leitor encontrado.'),
            ),
          );
        }
        return _ReadersList(readers: state.readers);
    }
  }
}

/// Barra do topo: caixa de pesquisa à esquerda; nome e avatar de quem tem a
/// sessão iniciada à direita.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // `context.select` lê só o utilizador do AuthBloc: a barra só é
    // redesenhada se o utilizador mudar.
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    final name = user == null
        ? ''
        : (user.nome.isEmpty ? user.email : user.nome);

    return Row(
      children: [
        // Pesquisa com no máximo 520 px de largura.
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: _SearchField(controller: controller, onChanged: onChanged),
          ),
        ),
        const Spacer(),
        if (user != null) ...[
          Flexible(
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
    );
  }
}

/// A caixa de pesquisa (a mesma no computador e no smartphone).
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.search),
        hintText: 'Pesquisar leitor',
      ),
    );
  }
}

/// Esqueleto da lista: três cartões vazios com a forma dos cartões de leitor.
class _ReadersSkeleton extends StatelessWidget {
  const _ReadersSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        children: [
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: SkeletonCard(
                padding: EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 140, height: 20),
                    SizedBox(height: 8),
                    SkeletonBox(width: 230, height: 14),
                    SizedBox(height: 14),
                    SkeletonBox(height: 48, radius: 12),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ocupa o espaço que sobra (`Expanded`) só quando [expand] é verdadeiro.
/// Na vertical (smartphone) o espaço é ilimitado e `Expanded` daria erro.
class _ExpandedIf extends StatelessWidget {
  const _ExpandedIf({required this.expand, required this.child});

  final bool expand;
  final Widget child;

  @override
  Widget build(BuildContext context) => expand ? Expanded(child: child) : child;
}

/// A lista de leitores: uma "linha" cartão por leitor.
class _ReadersList extends StatelessWidget {
  const _ReadersList({required this.readers});

  final List<Reader> readers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final narrow = MediaQuery.sizeOf(context).width < AppShell.wideBreakpoint;
    return Column(
      children: [
        // Um cartão por cada leitor da lista.
        for (final reader in readers)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: narrow
                  ? const EdgeInsets.all(14)
                  : const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.fundoSuperficie,
                border: Border.all(color: AppColors.bordaSuave),
                borderRadius: BorderRadius.circular(12),
              ),
              // Smartphone: informação em cima e o botão por baixo, a toda a
              // largura. Computador: botão ao lado.
              child: Flex(
                direction: narrow ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: narrow
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.center,
                children: [
                  // Nome (negrito) e, por baixo, nº de leitor e email.
                  _ExpandedIf(
                    expand: !narrow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(reader.nome, style: theme.textTheme.labelLarge),
                        const SizedBox(height: 2),
                        Text(
                          'Leitor n.º ${formatReaderNumber(reader.numeroLeitor)}'
                          ', ${reader.email}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16, height: 10),
                  // O Figma mostra aqui também a etiqueta "Em dia"/"1 atraso".
                  // Depende dos empréstimos (WP seguinte), por isso ainda
                  // não aparece.
                  OutlinedButton(
                    onPressed: () =>
                        context.read<ReadersCubit>().select(reader),
                    child: const Text('Ver detalhe'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Ecrã "Detalhe do leitor": avatar grande, nome, nº de leitor, contactos e
/// interesses. Os empréstimos e multas do Figma entram nos WP seguintes.
class _ReaderDetailView extends StatelessWidget {
  const _ReaderDetailView({required this.reader});

  final Reader reader;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Volta à lista (limpa a seleção no Cubit).
        TextButton.icon(
          onPressed: () => context.read<ReadersCubit>().clearSelection(),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Voltar aos leitores'),
        ),
        const SizedBox(height: 16),
        ReaderDetail(reader: reader),
      ],
    );
  }
}

/// Ficha de um leitor (RF-02).
class ReaderDetail extends StatelessWidget {
  const ReaderDetail({super.key, required this.reader});

  final Reader reader;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Um `if` dentro da lista só junta o telemóvel se existir; `join` une tudo num
    // texto separado por vírgulas.
    final contacts = [
      reader.email,
      if (reader.telemovel != null && reader.telemovel!.isNotEmpty)
        reader.telemovel!,
    ].join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // A fotografia fica em armazenamento privado (NF-F02), por isso
            // por agora mostramos as iniciais.
            UserAvatar(name: reader.nome, size: 96),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      reader.nome,
                      // No smartphone o título é mais pequeno (Figma: 26 px).
                      style:
                          MediaQuery.sizeOf(context).width >=
                              AppShell.wideBreakpoint
                          ? theme.textTheme.headlineMedium
                          : theme.textTheme.headlineSmall,
                    ),
                  ),
                  Text(
                    'Leitor n.º ${formatReaderNumber(reader.numeroLeitor)}',
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  // `SelectableText` deixa copiar o email e o telemóvel.
                  SelectableText(
                    contacts,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text('Interesses', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        if (reader.interesses.isEmpty)
          const Text('Sem interesses indicados.')
        else
          // `Wrap` quebra para a linha seguinte quando não cabe.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final interest in reader.interesses)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.fundoPessego,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    interest,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.textoBarro,
                    ),
                  ),
                ),
            ],
          ),
        // Figma: o detalhe do leitor mostra também os empréstimos e as multas.
        // Só ganham dados nos WP dos empréstimos e das multas.
        const SizedBox(height: 32),
        Text('Empréstimos', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        const _EmptyBox('Sem empréstimos ativos.'),
        const SizedBox(height: 32),
        Text('Multas', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        const _EmptyBox('Sem multas pendentes.'),
      ],
    );
  }
}

/// Cartão com uma frase, para secções ainda sem dados.
class _EmptyBox extends StatelessWidget {
  const _EmptyBox(this.text);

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
