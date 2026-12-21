// =============================================================================
// auth_repository.dart — o CONTRATO da autenticação
// =============================================================================
// Diz o que se pode fazer (entrar, registar, sair) sem dizer como. O Bloc só
// conhece este contrato; a versão com Supabase está em data/. Vantagem: nos
// testes entregas um repositório falso e não precisas de internet.
// =============================================================================

import 'app_user.dart';

// Um erro nosso, já em português. A página só tem de mostrar `message`.
/// Erro de autenticação com uma mensagem já pronta para mostrar ao utilizador.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => 'AuthFailure: $message';
}

// `abstract` = não se criam objetos dela; outra classe tem de a implementar e
// escrever todos os métodos.
/// Contrato de autenticação. A implementação real usa o Supabase Auth;
/// nos testes é substituída por um repositório falso.
abstract class AuthRepository {
  // `Future<AppUser?>` = "mais tarde dou um utilizador, ou null".
  /// Utilizador com sessão ativa, ou `null`.
  Future<AppUser?> currentUser();

  // Um `Stream` é como um Future que pode entregar valores várias vezes.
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
