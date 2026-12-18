import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/supabase_auth_repository.dart';
import 'features/profile/data/supabase_profile_repository.dart';
import 'features/readers/data/supabase_readers_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!AppConfig.isConfigured) {
    runApp(const _MissingConfigApp());
    return;
  }

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );
  final client = Supabase.instance.client;

  runApp(
    BibliotecaApp(
      authRepository: SupabaseAuthRepository(client),
      readersRepository: SupabaseReadersRepository(client),
      profileRepository: SupabaseProfileRepository(client),
    ),
  );
}

/// Mostrada quando falta o `env.json`, em vez de a app falhar sem explicação.
class _MissingConfigApp extends StatelessWidget {
  const _MissingConfigApp();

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
