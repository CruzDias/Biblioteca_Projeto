// =============================================================================
// profile_cubit.dart — a lógica da página de perfil
// =============================================================================
// Cubit = guarda o estado do ecrã e tem métodos que o mudam com `emit`.
// A página chama `load`, `toggleInterest`, `save` e `changePhoto`.
// =============================================================================

import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/profile.dart';
import '../../domain/profile_repository.dart';

enum ProfileStatus { loading, ready, failure }

// A "fotografia" do ecrã num dado momento.
class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.profile,
    this.photoUrl,
    this.isBusy = false,
    this.message,
  });

  final ProfileStatus status;
  final Profile? profile;
  final String? photoUrl;

  /// Verdadeiro enquanto se guarda ou se envia a fotografia.
  final bool isBusy;

  /// Aviso a mostrar uma vez (sucesso ou erro).
  final String? message;

  // Copia o estado mudando só o que for indicado (`??` = senão mantém o atual).
  ProfileState copyWith({
    ProfileStatus? status,
    Profile? profile,
    String? photoUrl,
    bool? isBusy,
    String? message,
  }) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      photoUrl: photoUrl ?? this.photoUrl,
      isBusy: isBusy ?? this.isBusy,
      message: message, // não se copia: cada aviso aparece só uma vez
    );
  }

  @override
  List<Object?> get props => [status, profile, photoUrl, isBusy, message];
}

/// Lógica da página de perfil: carregar, escolher interesses, guardar e
/// trocar a fotografia.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository) : super(const ProfileState());

  final ProfileRepository _repository;

  /// Tamanho máximo da fotografia: 5 MB (igual ao limite no Supabase).
  static const maxPhotoBytes = 5 * 1024 * 1024;

  // Lê o perfil e, se houver fotografia, pede um endereço temporário para ela.
  Future<void> load() async {
    emit(const ProfileState());
    try {
      final profile = await _repository.load();
      final path = profile.fotoPath;
      final url = path == null || path.isEmpty
          ? null
          : await _repository.photoUrl(path);
      emit(
        ProfileState(
          status: ProfileStatus.ready,
          profile: profile,
          photoUrl: url,
        ),
      );
    } on ProfileFailure catch (e) {
      emit(ProfileState(status: ProfileStatus.failure, message: e.message));
    } catch (_) {
      emit(
        const ProfileState(
          status: ProfileStatus.failure,
          message: 'Não foi possível carregar o perfil.',
        ),
      );
    }
  }

  /// Marca ou desmarca um interesse (só fica gravado ao "Guardar").
  void toggleInterest(String interest) {
    final profile = state.profile;
    if (profile == null) return;
    // `...` copia os elementos para uma lista NOVA. Se alterássemos a antiga, o
    // estado anterior e o novo seriam iguais e o ecrã não se redesenhava.
    final interests = [...profile.interesses];
    // `remove` devolve false se não existia; nesse caso, acrescenta-se.
    if (!interests.remove(interest)) interests.add(interest);
    emit(state.copyWith(profile: profile.copyWith(interesses: interests)));
  }

  // Ignora o clique se já estiver a guardar (`isBusy`).
  Future<void> save({
    required String nome,
    required String telemovel,
    required String morada,
  }) async {
    final profile = state.profile;
    if (profile == null || state.isBusy) return;
    final updated = profile.copyWith(
      nome: nome.trim(),
      telemovel: telemovel.trim(),
      morada: morada.trim(),
    );
    await _run(() async {
      await _repository.save(updated);
      emit(state.copyWith(profile: updated, message: 'Alterações guardadas.'));
    });
  }

  // Valida tamanho e tipo antes de enviar, para não gastar rede à toa.
  Future<void> changePhoto(Uint8List bytes, String extension) async {
    if (state.profile == null || state.isBusy) return;
    if (bytes.length > maxPhotoBytes) {
      emit(state.copyWith(message: 'A fotografia tem de ter menos de 5 MB.'));
      return;
    }
    if (!const ['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
      emit(state.copyWith(message: 'Escolha uma imagem JPG, PNG ou WebP.'));
      return;
    }
    await _run(() async {
      final path = await _repository.uploadPhoto(bytes, extension);
      final url = await _repository.photoUrl(path);
      emit(
        state.copyWith(
          profile: state.profile!.copyWith(fotoPath: path),
          photoUrl: url,
          message: 'Fotografia atualizada.',
        ),
      );
    });
  }

  // Recebe uma FUNÇÃO como argumento. Assim `save` e `changePhoto` partilham o
  // mesmo "a carregar + tratar erros".
  /// Elimina a conta (RF-05). Devolve `true` se correu bem, para a página
  /// saber que deve terminar a sessão.
  Future<bool> deleteAccount() async {
    if (state.isBusy) return false;
    var deleted = false;
    await _run(() async {
      await _repository.deleteAccount();
      deleted = true;
    });
    return deleted;
  }

  /// Marca "ocupado", corre a ação e transforma erros em avisos.
  Future<void> _run(Future<void> Function() action) async {
    emit(state.copyWith(isBusy: true));
    try {
      await action();
      emit(state.copyWith(isBusy: false, message: state.message));
    } on ProfileFailure catch (e) {
      emit(state.copyWith(isBusy: false, message: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          isBusy: false,
          message: 'Ocorreu um erro. Tente de novo.',
        ),
      );
    }
  }
}
