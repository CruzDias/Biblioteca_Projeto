// =============================================================================
// suggestions_cubit.dart — a lógica da página de sugestões (RF-04)
// =============================================================================
// Dois passos:
//   1. ler os interesses do leitor (o ProfileRepository já sabe fazê-lo);
//   2. pedir os livros desses géneros (o SuggestionsRepository).
// Sem interesses não se pede nada: a página convida a escolhê-los (critério
// de aceitação do RF-04).
// =============================================================================

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../profile/domain/profile_repository.dart';
import '../../domain/author_summary.dart';
import '../../domain/book_suggestion.dart';
import '../../domain/suggestions_repository.dart';

enum SuggestionsStatus { loading, ready, noInterests, failure }

class SuggestionsState extends Equatable {
  const SuggestionsState({
    this.status = SuggestionsStatus.loading,
    this.interests = const [],
    this.books = const [],
    this.authors = const [],
    this.message,
  });

  final SuggestionsStatus status;
  final List<String> interests;
  final List<BookSuggestion> books;

  /// Autores da secção "Autores" do Início.
  final List<AuthorSummary> authors;
  final String? message;

  @override
  List<Object?> get props => [status, interests, books, authors, message];
}

class SuggestionsCubit extends Cubit<SuggestionsState> {
  SuggestionsCubit(this._profiles, this._suggestions)
    : super(const SuggestionsState());

  final ProfileRepository _profiles;
  final SuggestionsRepository _suggestions;

  Future<void> load() async {
    emit(const SuggestionsState());
    try {
      final interests = (await _profiles.load()).interesses;
      // Os autores não dependem dos interesses; se falharem, a secção fica
      // vazia em vez de estragar a página toda.
      final authors = await _suggestions.topAuthors().catchError(
        (_) => const <AuthorSummary>[],
      );
      if (interests.isEmpty) {
        emit(
          SuggestionsState(
            status: SuggestionsStatus.noInterests,
            authors: authors,
          ),
        );
        return;
      }
      final books = await _suggestions.forInterests(interests);
      emit(
        SuggestionsState(
          status: SuggestionsStatus.ready,
          interests: interests,
          books: books,
          authors: authors,
        ),
      );
    } on SuggestionsFailure catch (e) {
      emit(
        SuggestionsState(status: SuggestionsStatus.failure, message: e.message),
      );
    } catch (_) {
      emit(
        const SuggestionsState(
          status: SuggestionsStatus.failure,
          message: 'Não foi possível carregar as sugestões.',
        ),
      );
    }
  }
}
