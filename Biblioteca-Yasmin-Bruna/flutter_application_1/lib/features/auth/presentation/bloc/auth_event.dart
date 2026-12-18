part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Pede a sessão atual e fica a ouvir mudanças.
class AuthSubscriptionRequested extends AuthEvent {
  const AuthSubscriptionRequested();
}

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
