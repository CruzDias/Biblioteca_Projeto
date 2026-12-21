// =============================================================================
// auth_event.dart — os EVENTOS (o que pode acontecer)
// =============================================================================
// No padrão Bloc:
//   Evento (entrada) -> Bloc (decide) -> Estado (saída) -> Ecrã.
// Um evento é um pedido, por exemplo "a pessoa carregou em Entrar".
// `part of` = este ficheiro faz parte do auth_bloc.dart e usa os imports dele.
// =============================================================================

part of 'auth_bloc.dart';

// `sealed` = todos os tipos de evento estão neste ficheiro.
sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Pede a sessão atual e fica a ouvir mudanças.
class AuthSubscriptionRequested extends AuthEvent {
  const AuthSubscriptionRequested();
}

// O evento leva consigo os dados de que o Bloc precisa.
class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterSubmitted extends AuthEvent {
  const AuthRegisterSubmitted({
    required this.nome,
    required this.email,
    required this.telemovel,
    required this.password,
  });

  final String nome;
  final String email;
  final String telemovel;
  final String password;

  @override
  List<Object?> get props => [nome, email, telemovel, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
