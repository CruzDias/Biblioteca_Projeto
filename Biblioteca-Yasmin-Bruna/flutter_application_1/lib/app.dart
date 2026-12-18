import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/readers/domain/readers_repository.dart';

/// Raiz da aplicação: fornece os repositórios e o [AuthBloc] a toda a app.
class BibliotecaApp extends StatefulWidget {
  const BibliotecaApp({
    super.key,
    required this.authRepository,
    required this.readersRepository,
    this.useWebFonts = true,
  });

  final AuthRepository authRepository;
  final ReadersRepository readersRepository;

  /// Descarrega as fontes do guia de estilo (Lora e Atkinson Hyperlegible).
  /// Os testes desligam isto para não precisarem de rede.
  final bool useWebFonts;

  @override
  State<BibliotecaApp> createState() => _BibliotecaAppState();
}

class _BibliotecaAppState extends State<BibliotecaApp> {
  late final AuthBloc _authBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(widget.authRepository)
      ..add(const AuthSubscriptionRequested());
    _router = createRouter(_authBloc);
  }

  @override
  void dispose() {
    _router.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: widget.authRepository),
        RepositoryProvider<ReadersRepository>.value(
          value: widget.readersRepository,
        ),
      ],
      child: BlocProvider.value(
        value: _authBloc,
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
