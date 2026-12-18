part of 'auth_bloc.dart';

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
