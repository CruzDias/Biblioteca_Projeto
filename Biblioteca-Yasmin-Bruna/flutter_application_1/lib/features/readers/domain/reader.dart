// =============================================================================
// reader.dart — o modelo de um leitor
// =============================================================================
// Transforma uma linha da base de dados (Map: nome da coluna -> valor) num
// objeto Dart com tipos certos.
// =============================================================================

import 'package:equatable/equatable.dart';

/// Leitor registado na biblioteca (vista do bibliotecário).
class Reader extends Equatable {
  const Reader({
    required this.id,
    required this.nome,
    required this.email,
    this.numeroLeitor,
    this.telemovel,
    this.foto,
    this.interesses = const [],
  });

  final String id;
  final int? numeroLeitor;
  final String nome;
  final String email;
  final String? telemovel;

  /// Caminho da fotografia no Storage privado (não é um URL público).
  final String? foto;
  final List<String> interesses;

  // `factory` = construtor que faz trabalho antes de criar o objeto.
  /// Cria um leitor a partir de uma linha da tabela `pessoas`.
  factory Reader.fromMap(Map<String, dynamic> map) {
    return Reader(
      // `'${...}'` converte para texto. `as String?` diz o tipo esperado.
      id: '${map['id']}',
      numeroLeitor: (map['numero_leitor'] as num?)?.toInt(),
      nome: (map['nome'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      telemovel: map['telemovel'] as String?,
      foto: map['foto'] as String?,
      interesses: parseInterests(map['interesses']),
    );
  }

  // `map` transforma cada elemento, `where` filtra e `toList` volta a fazer uma
  // lista.
  /// Aceita `interesses` guardado como lista ou como texto separado por vírgulas.
  static List<String> parseInterests(Object? raw) {
    if (raw is List) {
      return raw.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).toList();
    }
    if (raw is String) {
      return raw
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }

  @override
  List<Object?> get props => [
    id,
    numeroLeitor,
    nome,
    email,
    telemovel,
    foto,
    interesses,
  ];
}
