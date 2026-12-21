// =============================================================================
// PÁGINA "CRIAR CONTA" (registo) — WP#1 — Figma: ecrã "Criar conta"
// =============================================================================
//
// O que faz: cria uma conta nova de LEITOR.
//
// Campos (como no Figma): nome, email, telemóvel, palavra-passe e a caixa de
// consentimento RGPD ("Aceito que a biblioteca trate os meus dados...").
//
// Como funciona (o "caminho" dos dados):
//
//   1. A pessoa preenche o formulário e carrega em "Criar conta".
//   2. Validamos tudo no ecrã (formatos, tamanho mínimo da palavra-passe,
//      consentimento RGPD marcado). Se algo estiver mal, mostramos o erro.
//   3. Enviamos o evento `AuthRegisterSubmitted` ao `AuthBloc`.
//   4. O Bloc pede ao Supabase para criar a conta. Há três resultados:
//        a) Erro (ex.: "já existe uma conta com este email")
//           -> mostramos uma mensagem.
//        b) Conta criada e sessão iniciada
//           -> o ROUTER leva-nos para a página do leitor.
//        c) Conta criada mas falta CONFIRMAR O EMAIL (`registrationPending`)
//           -> mostramos um aviso e voltamos ao login.
//
// Segurança: esta página NUNCA envia o "papel" (leitor/bibliotecário). Quem
// se regista é sempre leitor: a base de dados é que decide. Assim ninguém
// consegue tornar-se bibliotecário alterando o pedido.
// =============================================================================

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/validators.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_layout.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

// Segue o mesmo molde da página de login: formulário, controladores, `_submit`
// e um BlocConsumer. Estuda primeiro o login.
class _RegisterPageState extends State<RegisterPage> {
  /// Chave para validar o formulário todo de uma vez.
  final _formKey = GlobalKey<FormState>();

  /// Um controlador por campo, para ler o que foi escrito.
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  /// Mostrar/esconder a palavra-passe.
  bool _obscure = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Chamado ao carregar em "Criar conta".
  void _submit() {
    // Se algum campo (ou o consentimento) estiver inválido, o Flutter mostra
    // os erros e paramos aqui.
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<AuthBloc>().add(
      AuthRegisterSubmitted(
        nome: _nameController.text,
        email: _emailController.text,
        telemovel: _phoneController.text,
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthSessionState>(
      // O "listener" só corre em dois casos: apareceu uma mensagem de erro
      // nova, ou o registo ficou pendente de confirmação de email.
      listenWhen: (previous, current) =>
          (previous.errorMessage != current.errorMessage &&
              current.errorMessage != null) ||
          (!previous.registrationPending && current.registrationPending),
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
        if (state.registrationPending) {
          // Caso (c): conta criada, falta confirmar o email.
          messenger.showSnackBar(
            const SnackBar(
              content: Text(
                'Conta criada. Confirme o seu email e depois inicie sessão.',
              ),
            ),
          );
          context.go('/login');
        } else if (state.errorMessage != null) {
          // Caso (a): erro devolvido pelo servidor.
          messenger.showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (context, state) {
        return AuthLayout(
          title: 'Criar conta',
          child: Form(
            key: _formKey,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LabeledField(
                    label: 'Nome',
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    validator: Validators.name,
                  ),
                  const SizedBox(height: 18),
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
                    label: 'Telemóvel',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    validator: Validators.phone,
                  ),
                  const SizedBox(height: 18),
                  LabeledField(
                    label: 'Palavra-passe',
                    controller: _passwordController,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    onFieldSubmitted: (_) => _submit(),
                    helperText:
                        'Pelo menos ${Validators.minPasswordLength} caracteres.',
                    suffixIcon: IconButton(
                      tooltip: _obscure
                          ? 'Mostrar palavra-passe'
                          : 'Esconder palavra-passe',
                      icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    // Ao criar conta exigimos o tamanho mínimo.
                    validator: Validators.newPassword,
                  ),
                  const SizedBox(height: 18),

                  // Consentimento RGPD: obrigatório para criar a conta.
                  const _RgpdConsent(),
                  const SizedBox(height: 18),

                  // Botão desativado + rodinha enquanto o pedido decorre.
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
                        : const Text('Criar conta'),
                  ),
                  const SizedBox(height: 18),
                  TextButton(
                    onPressed: state.isSubmitting
                        ? null
                        : () => context.go('/login'),
                    child: const Text('Já tenho conta'),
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

/// Caixa de consentimento RGPD. É um `FormField` para entrar na validação do
/// formulário: se não estiver marcada, "Criar conta" mostra um erro.
class _RgpdConsent extends StatelessWidget {
  const _RgpdConsent();

  static const _text =
      'Aceito que a biblioteca trate os meus dados pessoais '
      'para gerir a minha conta (RGPD).';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // FormField transforma qualquer widget num campo do formulário, com valor
    // (`field.value`), validação e mensagem de erro.
    return FormField<bool>(
      initialValue: false,
      validator: (accepted) => accepted == true
          ? null
          : 'Tem de aceitar o tratamento dos dados para criar conta.',
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              // `didChange` guarda o novo valor e redesenha; o `!` inverte verdadeiro/falso.
              onTap: () => field.didChange(!(field.value ?? false)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: field.value ?? false,
                    onChanged: (v) => field.didChange(v ?? false),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(_text, style: theme.textTheme.bodyMedium),
                    ),
                  ),
                ],
              ),
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 4),
                child: Text(
                  field.errorText!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.estadoErro,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
