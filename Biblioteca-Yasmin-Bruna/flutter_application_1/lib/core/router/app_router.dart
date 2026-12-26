// =============================================================================
// app_router.dart — a navegação
// =============================================================================
// Cada página tem um endereço (rota), como num site. Antes de mostrar uma
// página, o router pergunta a `redirectFor` se a pessoa pode lá ir:
//   - ainda não se sabe se há sessão -> ecrã de espera;
//   - sem sessão                     -> login;
//   - com sessão                     -> página inicial do seu papel.
// =============================================================================

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/readers/presentation/pages/readers_page.dart';
import '../../features/suggestions/presentation/pages/home_page.dart';

// Os endereços num só sítio, para não haver erros de escrita espalhados.
// `abstract final` = não se criam objetos nem se herda dela.
/// Rotas da app.
abstract final class AppRoutes {
  static const splash = '/';
  static const home = '/inicio';
  static const login = '/login';
  static const register = '/registo';
  static const readers = '/leitores';
  static const profile = '/perfil';
}

// `condição ? a : b` significa "se a condição for verdadeira usa a, senão b".
/// Rota inicial de cada papel depois de iniciar sessão.
String homeFor(AppUser user) =>
    user.isLibrarian ? AppRoutes.readers : AppRoutes.home;

// `String?` = pode ser um texto ou `null`. Aqui `null` quer dizer "não
// redirecionar".
/// Decide para onde redirecionar, dado o estado da sessão e a rota pedida.
/// Devolve `null` para deixar a navegação seguir. É uma função pura para
/// poder ser testada. (A segurança real está na RLS do servidor, NF-F01;
/// isto só evita mostrar ecrãs que o utilizador não pode usar.)
String? redirectFor(AuthSessionState state, String location) {
  final isAuthRoute =
      location == AppRoutes.login || location == AppRoutes.register;

  // Um caso para cada estado possível da sessão.
  switch (state.status) {
    case AuthStatus.unknown:
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case AuthStatus.unauthenticated:
      return isAuthRoute ? null : AppRoutes.login;
    case AuthStatus.authenticated:
      // O `!` diz ao Dart "garanto que isto não é null" (há sessão, há utilizador).
      final user = state.user!;
      if (isAuthRoute || location == AppRoutes.splash) return homeFor(user);
      // Só o bibliotecário vê a lista de leitores. Isto é apenas conforto visual:
      // quem protege mesmo os dados são as regras RLS na base de dados.
      if (location == AppRoutes.readers && !user.isLibrarian) {
        return AppRoutes.home;
      }
      // O início de sugestões é do leitor (RF-04).
      if (location == AppRoutes.home && user.isLibrarian) {
        return AppRoutes.readers;
      }
      return null;
  }
}

// Cria o router e liga cada endereço à sua página.
GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    // Sempre que o estado da sessão muda (entrar/sair), o router volta a fazer o
    // `redirect`. É por isso que depois do login a página muda sozinha.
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
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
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

// Um "adaptador": o Bloc avisa através de um Stream (fluxo de valores ao longo
// do tempo), mas o router espera um ChangeNotifier. Esta classe traduz.
/// Faz o router reavaliar os redirecionamentos quando o estado muda.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    // Deixar de ouvir o Stream evita fugas de memória.
    _subscription.cancel();
    super.dispose();
  }
}
