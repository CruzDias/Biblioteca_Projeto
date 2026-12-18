import 'package:equatable/equatable.dart';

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

/// Utilizador autenticado, com o papel lido do perfil na base de dados.
class AppUser extends Equatable {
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

  @override
  List<Object?> get props => [id, email, nome, role];
}
