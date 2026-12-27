// =============================================================================
// author_summary.dart — o modelo de um autor na secção "Autores" do Início
// =============================================================================
// Só o que o cartão mostra: o nome e quantos livros o autor tem na biblioteca.
// =============================================================================

import 'package:equatable/equatable.dart';

class AuthorSummary extends Equatable {
  const AuthorSummary({required this.id, required this.nome, this.livros = 0});

  final String id;
  final String nome;
  final int livros;

  /// Cria o autor a partir de uma linha do Supabase.
  ///
  /// O pedido usa `autores_livros(count)`, que devolve uma lista com um único
  /// item `{count: 3}`: o número de ligações autor↔livro, ou seja, de livros.
  factory AuthorSummary.fromMap(Map<String, dynamic> map) {
    final counts = (map['autores_livros'] as List?) ?? const [];
    final count = counts.isEmpty ? 0 : (counts.first as Map)['count'];
    return AuthorSummary(
      id: '${map['id']}',
      nome: (map['nome'] as String?) ?? '',
      livros: count is int ? count : 0,
    );
  }

  @override
  List<Object?> get props => [id, nome, livros];
}
