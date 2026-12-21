// =============================================================================
// profile.dart — o modelo do perfil (RF-01)
// =============================================================================
// Parecido com o Reader, mas é sobre a PRÓPRIA pessoa e tem a morada.
// `= ''` e `= const []` são valores por omissão.
// =============================================================================

import 'package:equatable/equatable.dart';

/// Os dados pessoais de quem tem sessão iniciada (RF-01).
class Profile extends Equatable {
  const Profile({
    required this.nome,
    required this.email,
    this.telemovel = '',
    this.morada = '',
    this.numeroLeitor,
    this.fotoPath,
    this.interesses = const [],
  });

  final String nome;
  final String email;
  final String telemovel;
  final String morada;
  final int? numeroLeitor;

  /// Caminho do ficheiro no armazenamento privado (não é um endereço web).
  final String? fotoPath;
  final List<String> interesses;

  // `email` e `numeroLeitor` não estão nos parâmetros: a app não os pode alterar.
  Profile copyWith({
    String? nome,
    String? telemovel,
    String? morada,
    String? fotoPath,
    List<String>? interesses,
  }) {
    return Profile(
      nome: nome ?? this.nome,
      email: email,
      telemovel: telemovel ?? this.telemovel,
      morada: morada ?? this.morada,
      numeroLeitor: numeroLeitor,
      fotoPath: fotoPath ?? this.fotoPath,
      interesses: interesses ?? this.interesses,
    );
  }

  @override
  List<Object?> get props => [
    nome,
    email,
    telemovel,
    morada,
    numeroLeitor,
    fotoPath,
    interesses,
  ];
}

/// Géneros que o leitor pode escolher como interesses (lista do Figma).
/// Quando existir uma tabela de géneros (WP#2), a lista passa a vir de lá.
const availableInterests = [
  'Romance',
  'Policial',
  'Poesia',
  'Ficção científica',
  'Infantil',
  'Direito',
  'Medicina',
];
