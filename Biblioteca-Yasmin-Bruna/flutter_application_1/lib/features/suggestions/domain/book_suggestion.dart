// =============================================================================
// book_suggestion.dart — o modelo de um livro sugerido (RF-04)
// =============================================================================
// Resume só o que o ecrã precisa de mostrar: título, autores, género e se há
// algum exemplar livre para levar.
// =============================================================================

import 'package:equatable/equatable.dart';

class BookSuggestion extends Equatable {
  const BookSuggestion({
    required this.id,
    required this.titulo,
    required this.genero,
    this.autores = const [],
    this.disponivel = false,
  });

  final String id;
  final String titulo;
  final String genero;
  final List<String> autores;

  /// Verdadeiro se existe pelo menos um exemplar livre.
  final bool disponivel;

  /// Cria a sugestão a partir de uma linha devolvida pelo Supabase.
  ///
  /// O pedido traz também listas "embutidas" (autores e exemplares). Cada
  /// exemplar é um Map como `{estado: 'disponivel'}`; vemos se algum está livre.
  factory BookSuggestion.fromMap(Map<String, dynamic> map) {
    final copies = (map['exemplares'] as List?) ?? const [];
    final links = (map['autores_livros'] as List?) ?? const [];
    return BookSuggestion(
      id: '${map['id']}',
      titulo: (map['titulo'] as String?) ?? '',
      genero: (map['genero'] as String?) ?? '',
      // Cada ligação tem a forma {autores: {nome: '...'}}.
      autores: [
        for (final link in links)
          if (((link as Map)['autores'] as Map?)?['nome'] case final String n)
            n,
      ],
      disponivel: copies.any((copy) => (copy as Map)['estado'] == 'disponivel'),
    );
  }

  @override
  List<Object?> get props => [id, titulo, genero, autores, disponivel];
}
