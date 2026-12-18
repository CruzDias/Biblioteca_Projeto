import 'reader.dart';

/// Número máximo de leitores devolvidos por pesquisa (NF-P01).
const int readersPageSize = 20;

class ReadersFailure implements Exception {
  const ReadersFailure(this.message);

  final String message;

  @override
  String toString() => 'ReadersFailure: $message';
}

abstract class ReadersRepository {
  /// Pesquisa leitores por nome, email, telemóvel ou número de leitor.
  /// Com [query] vazio devolve os primeiros leitores por ordem alfabética.
  Future<List<Reader>> search(String query);
}
