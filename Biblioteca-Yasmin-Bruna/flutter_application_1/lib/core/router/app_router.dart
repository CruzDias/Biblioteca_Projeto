import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/readers/presentation/pages/readers_page.dart';

/// Rotas da app.
abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/registo';
  static const readers = '/leitores';
  static const profile = '/perfil';
}

/// Rota inicial de cada papel depois de iniciar sessão.
String homeFor(AppUser user) =>
    user.isLibrarian ? AppRoutes.readers : AppRoutes.profile;

/// Decide para onde redirecionar, dado o estado da sessão e a rota pedida.
/// Devolve `null` para deixar a navegação seguir. É uma função pura para
/// poder ser testada. (A segurança real está na RLS do servidor, NF-F01;
/// isto só evita mostrar ecrãs que o utilizador não pode usar.)
String? redirectFor(AuthSessionState state, String location) {
  final isAuthRoute =
      location == AppRoutes.login || location == AppRoutes.register;

  switch (state.status) {
    case AuthStatus.unknown:
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case AuthStatus.unauthenticated:
      return isAuthRoute ? null : AppRoutes.login;
    case AuthStatus.authenticated:
      final user = state.user!;
      if (isAuthRoute || location == AppRoutes.splash) return homeFor(user);
      if (location == AppRoutes.readers && !user.isLibrarian) {
        return AppRoutes.profile;
      }
      return null;
  }
}

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _StreamListenable(authBloc.stream),
    redirect: (context, state) =>
        redirectFor(authBloc.state, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.readers,
        builder: (context, state) => const ReadersPage(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfilePage(),
      ),
    ],
  );
}

/// Faz o router reavaliar os redirecionamentos quando o estado muda.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
