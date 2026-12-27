// =============================================================================
// supabase_suggestions_repository.dart — buscar as sugestões à base de dados
// =============================================================================
// Um só pedido traz o livro, os seus autores e os seus exemplares. O Supabase
// consegue "embutir" tabelas ligadas por chave estrangeira dentro do select:
//   autores_livros(autores(nome))  -> os autores de cada livro
//   exemplares(estado)             -> os exemplares de cada livro
// =============================================================================

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/author_summary.dart';
import '../domain/book_suggestion.dart';
import '../domain/suggestions_repository.dart';

class SupabaseSuggestionsRepository implements SuggestionsRepository {
  SupabaseSuggestionsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<BookSuggestion>> forInterests(List<String> interests) async {
    final filter = buildGenreFilter(interests);
    if (filter == null) return const [];
    try {
      final rows = await _client
          .from('livros')
          .select(
            'id, titulo, genero, autores_livros(autores(nome)), '
            'exemplares(estado)',
          )
          .or(filter)
          .order('titulo')
          .limit(100);
      final books = rows.map(BookSuggestion.fromMap).toList();

      // Livros com exemplares livres primeiro. Fazemos duas listas em vez de
      // `sort`, porque assim a ordem alfabética de cada grupo se mantém.
      final ordered = [
        ...books.where((book) => book.disponivel),
        ...books.where((book) => !book.disponivel),
      ];
      return ordered.take(suggestionsLimit).toList();
    } on PostgrestException {
      throw const SuggestionsFailure('Não foi possível carregar as sugestões.');
    }
  }

  @override
  Future<List<AuthorSummary>> topAuthors() async {
    try {
      // `autores_livros(count)` pede só o NÚMERO de livros de cada autor.
      final rows = await _client
          .from('autores')
          .select('id, nome, autores_livros(count)')
          .limit(50);
      final authors = rows.map(AuthorSummary.fromMap).toList();
      // Mais livros primeiro; em empate, por nome. Ficam os 10 primeiros.
      authors.sort((a, b) {
        final byBooks = b.livros.compareTo(a.livros);
        return byBooks != 0 ? byBooks : a.nome.compareTo(b.nome);
      });
      return authors.take(10).toList();
    } on PostgrestException {
      throw const SuggestionsFailure('Não foi possível carregar os autores.');
    }
  }
}

/// Monta o filtro `or` do PostgREST: "género parecido com A, ou com B, ...".
/// `ilike` ignora maiúsculas e `*` é "qualquer texto". Tira os caracteres que
/// têm significado na sintaxe do filtro, para o texto não o poder alterar.
/// Devolve `null` se não houver interesses.
String? buildGenreFilter(List<String> interests) {
  final genres = interests
      .map((g) => g.replaceAll(RegExp(r'[,()%*\\":]'), ' ').trim())
      .where((g) => g.isNotEmpty)
      .toList();
  if (genres.isEmpty) return null;
  return genres.map((g) => 'genero.ilike.*$g*').join(',');
}
