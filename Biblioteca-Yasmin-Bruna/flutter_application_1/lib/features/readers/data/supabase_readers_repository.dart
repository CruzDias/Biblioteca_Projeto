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
      var request = _client
          .from('pessoas')
          .select('id, numero_leitor, nome, email, telemovel, foto, interesses')
          .eq('tipo', 'leitor');

      final filter = buildReaderFilter(query);
      if (filter != null) request = request.or(filter);

      final rows = await request.order('nome').limit(readersPageSize);
      return rows.map(Reader.fromMap).toList();
    } on PostgrestException {
      throw const ReadersFailure('Não foi possível carregar os leitores.');
    }
  }
}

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
  final number = int.tryParse(query);
  if (number != null) filters.add('numero_leitor.eq.$number');
  return filters.join(',');
}
