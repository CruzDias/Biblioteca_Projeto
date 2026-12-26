// =============================================================================
// supabase_auth_repository.dart — a autenticação "a sério"
// =============================================================================
// Há duas coisas diferentes no Supabase:
//   - Supabase Auth: guarda email e palavra-passe e cria a sessão;
//   - tabela `pessoas`: guarda o nome e o papel (`tipo`).
// Este ficheiro junta as duas num só `AppUser`.
// =============================================================================

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

// `implements` = cumpre o contrato de AuthRepository.
/// Autenticação com o Supabase Auth. O papel (leitor/bibliotecário) vem da
/// tabela `pessoas`, ligada ao utilizador pela coluna `auth_id`.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  // `@override` indica que este método vem do contrato.
  @override
  Future<AppUser?> currentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _loadProfile(user);
  }

  // `asyncMap` transforma cada aviso do Supabase (entrou, saiu...) no nosso
  // AppUser, esperando pela leitura da tabela `pessoas`.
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
      // O Supabase compara a palavra-passe no servidor. A app nunca a guarda.
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthFailure('Não foi possível iniciar sessão.');
      }
      return await _loadProfile(user);
      // `on Tipo catch (e)` apanha só esse tipo de erro. Traduzimos e lançamos o
      // nosso AuthFailure, para o resto da app não depender do Supabase.
    } on AuthException catch (e) {
      throw AuthFailure(translateAuthError(e.message));
    }
  }

  // `data:` vai junto com o registo; um trigger na base de dados usa-o para criar
  // a linha em `pessoas`. Sem sessão na resposta = falta confirmar o email.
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

  // Vai à tabela `pessoas` buscar a linha ligada a este utilizador. Atenção ao
  // depurar: se a base de dados recusar a leitura, a pessoa entra como LEITOR.
  Future<AppUser> _loadProfile(User user) async {
    String? nome;
    String? tipo;
    try {
      // Equivale em SQL a:
      //   select nome, tipo from pessoas where auth_id = <id>;
      // `maybeSingle()` devolve uma linha ou null.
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

// Procura pedaços da mensagem em inglês. A última linha é o caso geral.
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
