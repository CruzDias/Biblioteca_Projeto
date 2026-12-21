// =============================================================================
// supabase_readers_repository.dart — a pesquisa na base de dados
// =============================================================================
// O código Dart abaixo é transformado num pedido à tabela `pessoas`; não se
// escreve SQL à mão.
// =============================================================================

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/reader.dart';
import '../domain/readers_repository.dart';

/// Pesquisa de leitores no Supabase. A segurança é garantida pela RLS na
/// tabela `pessoas`: um leitor não obtém registos de outros (NF-F02).
class SupabaseReadersRepository implements ReadersRepository {
  SupabaseReadersRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Reader>> search(String query) async {
    try {
      // `var` porque o pedido ainda vai ser completado. Em SQL seria:
      //   select ... from pessoas where tipo = 'leitor'
      var request = _client
          .from('pessoas')
          .select('id, numero_leitor, nome, email, telemovel, foto, interesses')
          .eq('tipo', 'leitor')
          // Esconde as contas eliminadas (RF-05), que ficam anonimizadas.
          .not('email', 'like', '*@eliminado.invalid');

      // Só filtra se a pessoa escreveu alguma coisa.
      final filter = buildReaderFilter(query);
      if (filter != null) request = request.or(filter);

      // Ordena por nome e limita os resultados; o pedido só é enviado no `await`.
      final rows = await request.order('nome').limit(readersPageSize);
      return rows.map(Reader.fromMap).toList();
    } on PostgrestException {
      throw const ReadersFailure('Não foi possível carregar os leitores.');
    }
  }
}

// `ilike` = "parecido com", sem ligar a maiúsculas. `*` = qualquer texto. As
// condições separadas por vírgulas num `or` significam "esta OU aquela".
// Tirar os caracteres especiais impede que o texto escrito altere o filtro.
/// Constrói o filtro `or` do PostgREST para a pesquisa de leitores, ou
/// `null` se a pesquisa estiver vazia. Remove os caracteres que têm
/// significado especial na sintaxe do filtro.
String? buildReaderFilter(String raw) {
  final query = raw.replaceAll(RegExp(r'[,()%*\\":]'), ' ').trim();
  if (query.isEmpty) return null;

  final filters = <String>[
    'nome.ilike.*$query*',
    'email.ilike.*$query*',
    'telemovel.ilike.*$query*',
  ];
  // `tryParse` devolve null se o texto não for um número (não dá erro).
  final number = int.tryParse(query);
  if (number != null) filters.add('numero_leitor.eq.$number');
  return filters.join(',');
}
