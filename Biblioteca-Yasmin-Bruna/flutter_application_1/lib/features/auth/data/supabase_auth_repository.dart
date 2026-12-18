import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

/// Autenticação com o Supabase Auth. O papel (leitor/bibliotecário) vem da
/// tabela `pessoas`, ligada ao utilizador pela coluna `auth_id`.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<AppUser?> currentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _loadProfile(user);
  }

  @override
  Stream<AppUser?> get userChanges {
    return _client.auth.onAuthStateChange.asyncMap((event) async {
      final user = event.session?.user;
      if (user == null) return null;
      return _loadProfile(user);
    });
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Não foi possível iniciar sessão.');
      }
      return await _loadProfile(user);
    } on AuthException catch (e) {
      throw AuthFailure(translateAuthError(e.message));
    }
  }

  @override
  Future<AppUser?> signUp({
    required String nome,
    required String email,
    required String telemovel,
    required String password,
  }) async {
    try {
      // O papel não é enviado: o servidor cria sempre um leitor.
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'nome': nome, 'telemovel': telemovel},
      );
      final user = response.user;
      if (response.session == null || user == null) return null;
      return await _loadProfile(user);
    } on AuthException catch (e) {
      throw AuthFailure(translateAuthError(e.message));
    }
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  Future<AppUser> _loadProfile(User user) async {
    String? nome;
    String? tipo;
    try {
      final row = await _client
          .from('pessoas')
          .select('nome, tipo')
          .eq('auth_id', user.id)
          .maybeSingle();
      nome = row?['nome'] as String?;
      tipo = row?['tipo'] as String?;
    } on PostgrestException {
      // Sem perfil legível: assume o papel de menor privilégio.
    }
    return AppUser(
      id: user.id,
      email: user.email ?? '',
      nome: nome ?? (user.userMetadata?['nome'] as String?) ?? '',
      role: UserRole.fromString(tipo),
    );
  }
}

/// Traduz as mensagens de erro do Supabase Auth para português.
String translateAuthError(String message) {
  final text = message.toLowerCase();
  if (text.contains('invalid login credentials')) {
    return 'Email ou palavra-passe incorretos.';
  }
  if (text.contains('email not confirmed')) {
    return 'Confirme o seu email antes de iniciar sessão.';
  }
  if (text.contains('already registered') || text.contains('already exists')) {
    return 'Já existe uma conta com este email.';
  }
  if (text.contains('password') && text.contains('characters')) {
    return 'A palavra-passe é demasiado curta.';
  }
  if (text.contains('rate limit') || text.contains('too many')) {
    return 'Demasiadas tentativas. Aguarde um momento e tente novamente.';
  }
  return 'Não foi possível concluir o pedido. Tente novamente.';
}
