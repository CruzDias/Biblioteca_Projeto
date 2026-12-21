// =============================================================================
// app_user.dart — quem está ligado à app
// =============================================================================
// Um "modelo": uma classe que só guarda dados. Está em domain/ porque não
// depende do Flutter nem do Supabase.
// =============================================================================

import 'package:equatable/equatable.dart';

// `enum` = lista fechada de valores possíveis. Evita comparar textos soltos
// pelo código.
/// Papel de um utilizador na app (NF-F01).
enum UserRole {
  leitor,
  bibliotecario;

  /// Converte o texto guardado na base de dados. Valores desconhecidos
  /// ficam com o papel de menor privilégio.
  static UserRole fromString(String? value) {
    return value == 'bibliotecario' ? UserRole.bibliotecario : UserRole.leitor;
  }
}

// `Equatable` faz dois objetos com os mesmos valores serem considerados iguais
// (`==`). O Bloc usa isso para saber se o estado mudou mesmo.
/// Utilizador autenticado, com o papel lido do perfil na base de dados.
class AppUser extends Equatable {
  // Construtor com parâmetros nomeados: cria-se com `AppUser(id: ..., nome: ...)`.
  // `final` nos campos = não mudam depois de criados.
  const AppUser({
    required this.id,
    required this.email,
    required this.nome,
    required this.role,
  });

  final String id;
  final String email;
  final String nome;
  final UserRole role;

  bool get isLibrarian => role == UserRole.bibliotecario;

  // Os campos que entram na comparação do Equatable.
  @override
  List<Object?> get props => [id, email, nome, role];
}
