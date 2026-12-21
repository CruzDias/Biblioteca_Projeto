// =============================================================================
// auth_state.dart — o ESTADO (a fotografia do momento)
// =============================================================================
// Tudo o que o ecrã precisa de saber sobre a sessão. Um estado nunca se altera:
// cria-se um novo e o Bloc emite-o.
// =============================================================================

part of 'auth_bloc.dart';

// unknown = a app acabou de abrir e ainda está a perguntar.
enum AuthStatus { unknown, authenticated, unauthenticated }

/// Estado da sessão. (O nome evita colidir com `AuthState` do Supabase.)
class AuthSessionState extends Equatable {
  const AuthSessionState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
    this.registrationPending = false,
  });

  final AuthStatus status;
  final AppUser? user;

  /// Verdadeiro enquanto um pedido de login/registo está a decorrer.
  final bool isSubmitting;

  /// Mensagem de erro para mostrar ao utilizador, se existir.
  final String? errorMessage;

  /// O registo foi feito mas falta confirmar o email.
  final bool registrationPending;

  // "Copia este estado mudando só o que eu indicar." Como `null` quer dizer "não
  // mexer", há `clearUser` e `clearError` para conseguir apagar um valor.
  AuthSessionState copyWith({
    AuthStatus? status,
    AppUser? user,
    bool clearUser = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    bool? registrationPending,
  }) {
    return AuthSessionState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      registrationPending: registrationPending ?? this.registrationPending,
    );
  }

  @override
  List<Object?> get props => [
    status,
    user,
    isSubmitting,
    errorMessage,
    registrationPending,
  ];
}
