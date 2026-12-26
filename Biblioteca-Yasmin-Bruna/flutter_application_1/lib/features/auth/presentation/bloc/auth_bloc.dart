// =============================================================================
// auth_bloc.dart — o cérebro da autenticação
// =============================================================================
// Recebe eventos, fala com o repositório e emite estados. Não desenha nada e
// não conhece o Supabase.
// =============================================================================

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/app_user.dart';
import '../../domain/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Mensagem usada quando falha algo que não é um erro de autenticação
/// (por exemplo, sem rede). NF-R02.
const String genericErrorMessage =
    'Não foi possível concluir o pedido. Verifique a ligação e tente novamente.';

// `Bloc<Evento, Estado>`. No construtor, `super(...)` define o estado inicial e
// cada `on<Evento>` diz que método trata esse evento.
class AuthBloc extends Bloc<AuthEvent, AuthSessionState> {
  AuthBloc(this._repository) : super(const AuthSessionState()) {
    on<AuthSubscriptionRequested>(_onSubscriptionRequested);
    on<AuthLoginSubmitted>(_onLoginSubmitted);
    on<AuthRegisterSubmitted>(_onRegisterSubmitted);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final AuthRepository _repository;

  // Traduz "tenho (ou não) um utilizador" num estado.
  AuthSessionState _stateFor(AppUser? user) {
    if (user == null) {
      return state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        isSubmitting: false,
      );
    }
    return state.copyWith(
      status: AuthStatus.authenticated,
      user: user,
      isSubmitting: false,
      clearError: true,
    );
  }

  // `emit` publica um estado novo; quem está a ouvir redesenha-se.
  Future<void> _onSubscriptionRequested(
    AuthSubscriptionRequested event,
    Emitter<AuthSessionState> emit,
  ) async {
    AppUser? current;
    try {
      current = await _repository.currentUser();
    } catch (_) {
      current = null;
    }
    emit(_stateFor(current));

    // Fica a ouvir o Stream: cada mudança de sessão vira um estado.
    await emit.forEach<AppUser?>(
      _repository.userChanges,
      onData: _stateFor,
      onError: (_, _) => state,
    );
  }

  // Este é o desenho típico de um pedido:
  //   1. emitir "a carregar";
  //   2. tentar (try);
  //   3. emitir o sucesso ou o erro.
  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthSessionState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        registrationPending: false,
      ),
    );
    try {
      final user = await _repository.signIn(
        email: event.email.trim(),
        password: event.password,
      );
      emit(_stateFor(user));
    } on AuthFailure catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.message));
      // Qualquer outro erro (ex.: sem internet). `_` = não preciso do objeto do erro.
    } catch (_) {
      emit(
        state.copyWith(isSubmitting: false, errorMessage: genericErrorMessage),
      );
    }
  }

  // Igual ao login, com um caso extra: conta criada à espera de confirmação.
  Future<void> _onRegisterSubmitted(
    AuthRegisterSubmitted event,
    Emitter<AuthSessionState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
        registrationPending: false,
      ),
    );
    try {
      final user = await _repository.signUp(
        nome: event.nome.trim(),
        email: event.email.trim(),
        telemovel: event.telemovel.trim(),
        password: event.password,
      );
      if (user == null) {
        // O servidor exige confirmação por email antes de iniciar sessão.
        emit(state.copyWith(isSubmitting: false, registrationPending: true));
      } else {
        emit(_stateFor(user));
      }
    } on AuthFailure catch (e) {
      emit(state.copyWith(isSubmitting: false, errorMessage: e.message));
    } catch (_) {
      emit(
        state.copyWith(isSubmitting: false, errorMessage: genericErrorMessage),
      );
    }
  }

  // Termina a sessão; o router vê o estado mudar e mostra o login.
  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthSessionState> emit,
  ) async {
    try {
      await _repository.signOut();
    } catch (_) {
      // Mesmo que o servidor falhe, a sessão local é terminada abaixo.
    }
    emit(_stateFor(null));
  }
}
