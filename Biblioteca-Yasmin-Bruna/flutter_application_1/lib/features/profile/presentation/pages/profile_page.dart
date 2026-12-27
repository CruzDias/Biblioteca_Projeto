// =============================================================================
// PÁGINA "PERFIL" — WP#1, RF-01 — Figma: ecrã "Perfil"
// =============================================================================
//
// O que faz: a pessoa consulta e altera os seus dados pessoais, a fotografia
// e os interesses (géneros de livros).
//
// Como funciona (o "caminho" dos dados):
//
//   1. Ao abrir, o `ProfileCubit` pede o perfil ao `ProfileRepository`
//      (que lê a tabela `pessoas` no Supabase).
//   2. Quando chega, preenchemos as caixas de texto.
//   3. Os interesses são botões: tocar marca ou desmarca.
//   4. "Guardar alterações" valida os campos e grava tudo.
//   5. "Mudar fotografia" abre o seletor de imagens e envia logo o ficheiro.
//
// O email aparece mas não se altera aqui (é o que se usa para entrar).
// O número de leitor é dado pela base de dados.
// =============================================================================

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../core/widgets/user_avatar.dart';
import '../../../auth/domain/validators.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/profile.dart';
import '../../domain/profile_repository.dart';
import '../cubit/profile_cubit.dart';

// Três peças nesta página:
//   ProfilePage  -> cria o Cubit;
//   _ProfileView -> escolhe o que mostrar (a carregar, erro ou formulário);
//   _ProfileForm -> o formulário.
/// Cria o Cubit, pede logo o perfil e desenha a moldura com o menu.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ProfileCubit(context.read<ProfileRepository>())..load(),
      child: const AppShell(
        title: 'Perfil',
        selected: 'Perfil',
        child: _ProfileView(),
      ),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      // `listener` faz ações (mostrar um aviso); `builder` desenha.
      // Mostra cada aviso (sucesso ou erro) numa barra em baixo.
      listenWhen: (previous, current) =>
          current.status == ProfileStatus.ready &&
          current.message != null &&
          previous.message != current.message,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.message!)));
      },
      builder: (context, state) {
        switch (state.status) {
          case ProfileStatus.loading:
            return const _ProfileSkeleton();
          case ProfileStatus.failure:
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message ?? 'Ocorreu um erro.'),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => context.read<ProfileCubit>().load(),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          case ProfileStatus.ready:
            return _ProfileForm(state: state);
        }
      },
    );
  }
}

/// Esqueleto do Perfil: a forma da página enquanto o perfil não chega.
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < AppShell.wideBreakpoint;
    final side = narrow ? 16.0 : 40.0;
    // Um campo: etiqueta pequena em cima e a caixa por baixo.
    const field = Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 80, height: 16),
          SizedBox(height: 8),
          SkeletonBox(height: 52, radius: 12),
        ],
      ),
    );
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(side, 28, side, 24),
      child: const Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 110, height: 30),
            SizedBox(height: 24),
            Row(
              children: [
                SkeletonBox(width: 96, height: 96, circle: true),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 150, height: 24),
                      SizedBox(height: 8),
                      SkeletonBox(width: 100, height: 16),
                      SizedBox(height: 12),
                      SkeletonBox(height: 48, radius: 12),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 28),
            SkeletonBox(width: 170, height: 26),
            SizedBox(height: 16),
            field,
            field,
            field,
          ],
        ),
      ),
    );
  }
}

/// O formulário. É `StatefulWidget` para guardar os controladores das caixas
/// de texto, preenchidos uma única vez com o perfil carregado.
class _ProfileForm extends StatefulWidget {
  const _ProfileForm({required this.state});

  final ProfileState state;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _address;

  // Os controladores são preenchidos aqui e não no `build`, senão cada redesenho
  // apagava o que a pessoa estava a escrever.
  @override
  void initState() {
    super.initState();
    final profile = widget.state.profile!;
    _name = TextEditingController(text: profile.nome);
    _email = TextEditingController(text: profile.email);
    _phone = TextEditingController(text: profile.telemovel);
    _address = TextEditingController(text: profile.morada);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ProfileCubit>().save(
      nome: _name.text,
      telemovel: _phone.text,
      morada: _address.text,
    );
  }

  // Guardamos o Cubit antes do `await`, porque depois de esperar o `context` pode
  // já não ser válido.
  /// Abre o seletor de imagens. A imagem é reduzida antes de ser enviada.
  Future<void> _pickPhoto() async {
    final cubit = context.read<ProfileCubit>();
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (file == null) return; // a pessoa fechou o seletor
    final extension = file.name.split('.').last.toLowerCase();
    await cubit.changePhoto(await file.readAsBytes(), extension);
  }

  /// RF-05: pede confirmação, elimina a conta e termina a sessão.
  Future<void> _deleteAccount() async {
    // Guardamos os dois antes dos `await` (ver `_pickPhoto`).
    final cubit = context.read<ProfileCubit>();
    final auth = context.read<AuthBloc>();

    // `showDialog` espera até a janela fechar e devolve o valor do `pop`.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar conta?'),
        content: const Text(
          'Os seus dados pessoais e a fotografia são apagados e deixa de '
          'conseguir iniciar sessão. Não é possível desfazer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar definitivamente'),
          ),
        ],
      ),
    );
    // `null` quando se fecha a janela carregando fora dela.
    if (confirmed != true) return;

    // Sem sessão, o router leva a pessoa ao login.
    if (await cubit.deleteAccount()) auth.add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;
    final profile = state.profile!;
    final isLibrarian = context.select(
      (AuthBloc bloc) => bloc.state.user?.isLibrarian ?? false,
    );
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < AppShell.wideBreakpoint;
    final side = narrow ? 16.0 : 40.0;

    // `{...a, ...b}` cria um Set (conjunto): junta as duas listas sem repetidos.
    // Interesses a mostrar: a lista do Figma mais os que já estavam gravados.
    final interests = {...availableInterests, ...profile.interesses};

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(side, 28, side, 56),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Barra do topo: nome e iniciais à direita. No smartphone (Figma)
            // não existe: a página começa logo no título.
            if (!narrow) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: Text(
                      profile.nome,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  const SizedBox(width: 12),
                  UserAvatar(name: profile.nome),
                ],
              ),
              const SizedBox(height: 32),
            ],
            Semantics(
              header: true,
              child: Text(
                'Perfil',
                style: narrow
                    ? theme.textTheme.headlineSmall
                    : theme.textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 24),

            // Fotografia (ou iniciais), nome, número e botão de trocar.
            Row(
              children: [
                _Photo(name: profile.nome, url: state.photoUrl),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.nome, style: theme.textTheme.titleLarge),
                      if (!isLibrarian && profile.numeroLeitor != null)
                        Text(
                          'Leitor n.º '
                          '${profile.numeroLeitor.toString().padLeft(4, '0')}',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.textoSecundario,
                          ),
                        ),
                      const SizedBox(height: 4),
                      OutlinedButton(
                        onPressed: state.isBusy ? null : _pickPhoto,
                        child: const Text('Mudar fotografia'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            Text('Dados pessoais', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            _buildFields(isLibrarian),
            const SizedBox(height: 32),

            Text('Interesses', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                // Um botão por interesse; o Cubit marca ou desmarca.
                for (final interest in interests)
                  _InterestChip(
                    label: interest,
                    selected: profile.interesses.contains(interest),
                    onTap: () =>
                        context.read<ProfileCubit>().toggleInterest(interest),
                  ),
              ],
            ),
            const SizedBox(height: 32),

            // Os botões. No smartphone ocupam a largura toda, um por baixo do
            // outro (`stretch`), como no Figma.
            Flex(
              direction: narrow ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: narrow
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.center,
              mainAxisSize: narrow ? MainAxisSize.max : MainAxisSize.min,
              children: [
                FilledButton(
                  onPressed: state.isBusy ? null : _save,
                  child: Text(
                    state.isBusy ? 'A guardar...' : 'Guardar alterações',
                  ),
                ),
                SizedBox(width: 12, height: 12),
                // RF-05. Só para leitores.
                if (!isLibrarian)
                  TextButton(
                    onPressed: state.isBusy ? null : _deleteAccount,
                    child: const Text('Eliminar conta'),
                  ),
                // No smartphone não há menu lateral com "Sair" (o Figma não
                // desenha este botão, mas sem ele não se consegue sair).
                if (narrow)
                  TextButton(
                    onPressed: () => context.read<AuthBloc>().add(
                      const AuthLogoutRequested(),
                    ),
                    child: const Text('Sair'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Com 600 px ou mais, cada campo ocupa metade (menos o espaço de 20 px).
  /// Os campos em duas colunas quando há espaço, como no Figma.
  Widget _buildFields(bool isLibrarian) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth >= 600
              ? (constraints.maxWidth - 20) / 2
              : constraints.maxWidth;
          return Wrap(
            spacing: 20,
            runSpacing: 18,
            children: [
              SizedBox(
                width: width,
                child: LabeledField(
                  label: 'Nome',
                  controller: _name,
                  validator: Validators.name,
                ),
              ),
              SizedBox(
                width: width,
                child: LabeledField(
                  label: 'Email',
                  controller: _email,
                  readOnly: true,
                ),
              ),
              SizedBox(
                width: width,
                child: LabeledField(
                  label: 'Telemóvel',
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  // Um bibliotecário pode não ter telemóvel registado.
                  validator: (value) =>
                      isLibrarian && (value ?? '').trim().isEmpty
                      ? null
                      : Validators.phone(value),
                ),
              ),
              SizedBox(
                width: width,
                child: LabeledField(label: 'Morada', controller: _address),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A fotografia redonda; sem fotografia, mostra as iniciais.
class _Photo extends StatelessWidget {
  const _Photo({required this.name, required this.url});

  final String name;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final initials = UserAvatar(name: name, size: 96);
    final address = url;
    if (address == null) return initials;
    // ClipOval recorta a imagem em círculo. `errorBuilder` mostra as iniciais se a
    // imagem não carregar.
    return ClipOval(
      child: Image.network(
        address,
        width: 96,
        height: 96,
        fit: BoxFit.cover,
        semanticLabel: 'Fotografia de $name',
        errorBuilder: (_, _, _) => initials,
      ),
    );
  }
}

/// Um interesse: cheio quando escolhido, só contorno quando não.
class _InterestChip extends StatelessWidget {
  const _InterestChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.acaoBarro : AppColors.fundoSuperficie,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.acaoBarro : AppColors.bordaForte,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: selected
                    ? AppColors.textoInverso
                    : AppColors.textoPrincipal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
