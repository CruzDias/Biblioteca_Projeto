import 'app_user.dart';

/// Erro de autenticação com uma mensagem já pronta para mostrar ao utilizador.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => 'AuthFailure: $message';
}

/// Contrato de autenticação. A implementação real usa o Supabase Auth;
/// nos testes é substituída por um repositório falso.
abstract class AuthRepository {
  /// Utilizador com sessão ativa, ou `null`.
  Future<AppUser?> currentUser();

  /// Emite o utilizador sempre que a sessão muda (entrada, saída, expiração).
  Stream<AppUser?> get userChanges;

  Future<AppUser> signIn({required String email, required String password});

  /// Regista um novo leitor. Devolve `null` quando o servidor exige
  /// confirmação por email antes de iniciar sessão.
  Future<AppUser?> signUp({
    required String nome,
    required String email,
    required String telemovel,
    required String password,
  });

  Future<void> signOut();
}
