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

class AuthBloc extends Bloc<AuthEvent, AuthSessionState> {
  AuthBloc(this._repository) : super(const AuthSessionState()) {
    on<AuthSubscriptionRequested>(_onSubscriptionRequested);
    on<AuthLoginSubmitted>(_onLoginSubmitted);
    on<AuthRegisterSubmitted>(_onRegisterSubmitted);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  final AuthRepository _repository;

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

    await emit.forEach<AppUser?>(
      _repository.userChanges,
      onData: _stateFor,
      onError: (_, _) => state,
    );
  }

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
    } catch (_) {
      emit(
        state.copyWith(isSubmitting: false, errorMessage: genericErrorMessage),
      );
    }
  }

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
