// =============================================================================
// PÁGINA "ENTRAR" (login) — WP#1 — Figma: ecrã "Entrar"
// =============================================================================
//
// O que faz: pede email e palavra-passe e inicia sessão.
//
// Como funciona (o "caminho" dos dados):
//
//   1. A pessoa preenche o formulário e carrega em "Entrar".
//   2. Validamos os campos NO ECRÃ (email com formato certo, palavra-passe
//      não vazia). Se algo estiver mal, mostramos o erro e paramos aqui.
//   3. Se estiver tudo bem, enviamos o evento `AuthLoginSubmitted` ao
//      `AuthBloc`. A página NÃO fala com o Supabase diretamente.
//   4. O AuthBloc pede ao repositório para iniciar sessão e emite estados:
//        - `isSubmitting: true`  -> botão desativado e rodinha a rodar
//        - `errorMessage`        -> mostramos uma mensagem (SnackBar)
//        - autenticado           -> o ROUTER leva-nos para a página certa
//          (bibliotecário -> /leitores, leitor -> /perfil). Esta página não
//          navega sozinha depois do login.
//
// A página só desenha o estado e envia eventos. A lógica fica no Bloc.
//
// Nota: o Figma tem também "Ver catálogo sem entrar". O catálogo ainda não
// existe (é de outro WP), por isso essa ligação fica para quando existir.
// =============================================================================

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/labeled_field.dart';
import '../../domain/validators.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_layout.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

// O estado aqui é só do ecrã (texto escrito, olho aberto ou fechado). O estado
// da sessão está no AuthBloc.
class _LoginPageState extends State<LoginPage> {
  /// Chave que nos deixa validar todos os campos do formulário de uma vez.
  final _formKey = GlobalKey<FormState>();

  /// Controladores: permitem ler o que foi escrito em cada campo.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  /// Se a palavra-passe está escondida (bolinhas) ou visível.
  bool _obscure = true;

  // Os controladores ocupam memória: libertam-se quando a página fecha.
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Chamado ao carregar em "Entrar" (ou Enter no campo da palavra-passe).
  void _submit() {
    // `validate()` corre os validadores de cada campo; devolve false se
    // algum falhar (e o próprio Flutter mostra as mensagens de erro).
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // `context.read` vai buscar o Bloc que a app.dart forneceu; `add` envia-lhe o
    // evento.
    // Tudo válido: pedimos ao Bloc para iniciar sessão.
    context.read<AuthBloc>().add(
      AuthLoginSubmitted(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // `BlocConsumer` = `BlocListener` (reage a mudanças, ex.: mostrar uma
    // mensagem) + `BlocBuilder` (desenha o ecrã conforme o estado).
    return BlocConsumer<AuthBloc, AuthSessionState>(
      // Só reage quando aparece uma NOVA mensagem de erro, para não repetir
      // o SnackBar em cada mudança de estado.
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      },
      builder: (context, state) {
        return AuthLayout(
          title: 'Entrar',
          child: Form(
            key: _formKey,
            // `AutofillGroup` deixa o navegador/telemóvel sugerir os dados
            // guardados (email e palavra-passe).
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LabeledField(
                    label: 'Email',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 18),
                  LabeledField(
                    label: 'Palavra-passe',
                    controller: _passwordController,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    // Enter no teclado também submete o formulário.
                    onFieldSubmitted: (_) => _submit(),
                    // Botão "olho" para mostrar/esconder a palavra-passe.
                    suffixIcon: IconButton(
                      tooltip: _obscure
                          ? 'Mostrar palavra-passe'
                          : 'Esconder palavra-passe',
                      icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                      // `setState` muda o valor e pede ao Flutter para redesenhar este widget.
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    // No login só exigimos que não esteja vazia (não
                    // dizemos o tamanho mínimo a quem tenta entrar).
                    validator: Validators.existingPassword,
                  ),
                  const SizedBox(height: 18),

                  // Botão principal. Enquanto o pedido decorre fica
                  // desativado (`onPressed: null`) e mostra uma rodinha, para
                  // não se clicar duas vezes.
                  FilledButton(
                    onPressed: state.isSubmitting ? null : _submit,
                    child: state.isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Entrar'),
                  ),
                  const SizedBox(height: 18),

                  // Botão secundário: vai para a página de registo.
                  OutlinedButton(
                    onPressed: state.isSubmitting
                        ? null
                        : () => context.go('/registo'),
                    child: const Text('Criar conta'),
                  ),
                  const SizedBox(height: 8),

                  // Figma: ver o catálogo sem iniciar sessão. O catálogo ainda
                  // não existe, por isso por agora só avisa.
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Catálogo: disponível em breve.'),
                          ),
                        );
                    },
                    child: const Text('Ver catálogo sem entrar'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
