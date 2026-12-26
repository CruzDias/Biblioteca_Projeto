// =============================================================================
// main.dart — o ponto de partida da aplicação
// =============================================================================
// É o primeiro ficheiro a correr. A app está organizada em camadas:
//
//   domain/        o QUE a app faz (modelos e contratos dos repositórios)
//   data/          COMO o faz (conversa com o Supabase)
//   presentation/  o que se VÊ (páginas) e a lógica do ecrã (Bloc/Cubit)
//
// Caminho de um pedido: Página -> Bloc/Cubit -> Repositório -> Supabase.
// A resposta volta pelo mesmo caminho e a página redesenha-se.
// Boa ordem para estudar: main -> app -> app_router -> autenticação ->
// leitores -> perfil.
// =============================================================================

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/supabase_auth_repository.dart';
import 'features/profile/data/supabase_profile_repository.dart';
import 'features/readers/data/supabase_readers_repository.dart';
import 'features/suggestions/data/supabase_suggestions_repository.dart';

// `Future` = algo que só termina mais tarde. `async` permite usar `await`
// ("espera que isto acabe antes de continuar").
Future<void> main() async {
  // Prepara o Flutter. É obrigatório quando se faz algo assíncrono antes do
  // `runApp`.
  WidgetsFlutterBinding.ensureInitialized();

  // Sem as chaves do Supabase não vale a pena continuar: mostramos um ecrã a
  // explicar o que falta e saímos com `return`.
  if (!AppConfig.isConfigured) {
    runApp(const _MissingConfigApp());
    return;
  }

  // Liga a app ao projeto Supabase. Só se faz uma vez.
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );
  final client = Supabase.instance.client;

  // `runApp` desenha o primeiro widget. Em Flutter tudo é um widget.
  // Aqui criamos os repositórios e ENTREGAMO-LOS à app (chama-se "injeção de
  // dependências"). Assim a app não sabe que existe Supabase, e nos testes podes
  // entregar repositórios falsos.
  runApp(
    BibliotecaApp(
      authRepository: SupabaseAuthRepository(client),
      readersRepository: SupabaseReadersRepository(client),
      profileRepository: SupabaseProfileRepository(client),
      suggestionsRepository: SupabaseSuggestionsRepository(client),
    ),
  );
}

// `_` no início do nome = privado, só visível neste ficheiro.
// `StatelessWidget` = widget que não guarda nada que mude.
/// Mostrada quando falta o `env.json`, em vez de a app falhar sem explicação.
class _MissingConfigApp extends StatelessWidget {
  const _MissingConfigApp();

  // `build` descreve o que aparece no ecrã. O Flutter chama-o quando precisa de
  // desenhar.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: SelectableText(
              'Falta a configuração do Supabase.\n\n'
              '1. Copie env.example.json para env.json\n'
              '2. Preencha SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY\n'
              '3. Execute: flutter run -d edge --dart-define-from-file=env.json',
            ),
          ),
        ),
      ),
    );
  }
}
