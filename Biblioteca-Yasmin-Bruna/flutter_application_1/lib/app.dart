// =============================================================================
// app.dart — a raiz da aplicação
// =============================================================================
// Junta três peças que todas as páginas usam:
//   1. os repositórios (acesso aos dados);
//   2. o AuthBloc (sabe quem tem a sessão iniciada);
//   3. o router (decide que página mostrar).
// =============================================================================

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/profile/domain/profile_repository.dart';
import 'features/readers/domain/readers_repository.dart';
import 'features/suggestions/domain/suggestions_repository.dart';

// `StatefulWidget` = widget com estado. Divide-se em duas classes: esta recebe
// os dados e a `_BibliotecaAppState` guarda o que vive enquanto a app vive.
/// Raiz da aplicação: fornece os repositórios e o [AuthBloc] a toda a app.
class BibliotecaApp extends StatefulWidget {
  const BibliotecaApp({
    super.key,
    required this.authRepository,
    required this.readersRepository,
    required this.profileRepository,
    required this.suggestionsRepository,
    this.useWebFonts = true,
  });

  final AuthRepository authRepository;
  final ReadersRepository readersRepository;
  final ProfileRepository profileRepository;
  final SuggestionsRepository suggestionsRepository;

  /// Descarrega as fontes do guia de estilo (Lora e Atkinson Hyperlegible).
  /// Os testes desligam isto para não precisarem de rede.
  final bool useWebFonts;

  @override
  State<BibliotecaApp> createState() => _BibliotecaAppState();
}

class _BibliotecaAppState extends State<BibliotecaApp> {
  // `late final` = recebe valor mais tarde (no initState) e uma única vez.
  late final AuthBloc _authBloc;
  late final GoRouter _router;

  // Corre uma só vez, quando o widget nasce. O Bloc e o router são criados aqui,
  // e não no `build`, para não serem recriados a cada redesenho.
  @override
  void initState() {
    super.initState();
    // `..` (cascata) chama um método no objeto acabado de criar. `add` envia um
    // evento ao Bloc: "começa a vigiar a sessão".
    _authBloc = AuthBloc(widget.authRepository)
      ..add(const AuthSubscriptionRequested());
    _router = createRouter(_authBloc);
  }

  // Corre quando o widget desaparece: libertamos o que criámos.
  @override
  void dispose() {
    _router.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Os "providers" colocam objetos no topo da árvore de widgets. Qualquer página
    // lá em baixo os obtém com `context.read<Tipo>()`, sem os passar à mão.
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: widget.authRepository),
        RepositoryProvider<ReadersRepository>.value(
          value: widget.readersRepository,
        ),
        RepositoryProvider<ProfileRepository>.value(
          value: widget.profileRepository,
        ),
        RepositoryProvider<SuggestionsRepository>.value(
          value: widget.suggestionsRepository,
        ),
      ],
      // O mesmo, mas para o Bloc. `.value` = entregar um objeto que já existe.
      child: BlocProvider.value(
        value: _authBloc,
        // MaterialApp dá o tema e a navegação. `.router` = a navegação é feita pelo
        // go_router.
        child: MaterialApp.router(
          title: 'Biblioteca Municipal',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(useWebFonts: widget.useWebFonts),
          routerConfig: _router,
        ),
      ),
    );
  }
}
