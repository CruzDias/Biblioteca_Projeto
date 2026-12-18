import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';

// =============================================================================
// PÁGINA "A MINHA CONTA" (vista do leitor) — WP#1
// =============================================================================
//
// É a primeira página que um LEITOR vê depois de iniciar sessão (o router
// decide isso em `app_router.dart`; o bibliotecário vai para /leitores).
// Por agora só mostra os dados da conta. A edição do perfil (RF-01: dados,
// fotografia, interesses) e a eliminação da conta (RF-05) são o passo seguinte.
// =============================================================================

/// Página inicial do leitor.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('A minha conta'),
        actions: [
          IconButton(
            tooltip: 'Terminar sessão',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                context.read<AuthBloc>().add(const AuthLogoutRequested()),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Olá, ${user?.nome.isNotEmpty == true ? user!.nome : 'leitor'}!',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(user?.email ?? '', style: theme.textTheme.bodyLarge),
                const SizedBox(height: 24),
                const Text(
                  'Em breve poderá consultar e atualizar os seus dados, '
                  'a fotografia e os interesses.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
