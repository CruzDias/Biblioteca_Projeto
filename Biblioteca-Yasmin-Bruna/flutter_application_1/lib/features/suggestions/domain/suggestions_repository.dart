// =============================================================================
// suggestions_repository.dart — o contrato das sugestões (RF-04)
// =============================================================================
// Mesma ideia dos outros repositórios: aqui o QUE, em data/ o COMO.
// =============================================================================

import 'author_summary.dart';
import 'book_suggestion.dart';

/// Máximo de sugestões mostradas de cada vez (NF-P01).
const int suggestionsLimit = 20;

class SuggestionsFailure implements Exception {
  const SuggestionsFailure(this.message);

  final String message;
}

abstract interface class SuggestionsRepository {
  /// Livros cujo género é um dos [interests]. Os que têm exemplares livres
  /// vêm primeiro; dentro de cada grupo, por ordem alfabética do título.
  Future<List<BookSuggestion>> forInterests(List<String> interests);

  /// Autores com mais livros na biblioteca, para a secção "Autores" do Início.
  Future<List<AuthorSummary>> topAuthors();
}
