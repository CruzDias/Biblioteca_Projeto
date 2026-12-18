import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/profile.dart';
import '../../domain/profile_repository.dart';

enum ProfileStatus { loading, ready, failure }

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
    final interests = [...profile.interesses];
    if (!interests.remove(interest)) interests.add(interest);
    emit(state.copyWith(profile: profile.copyWith(interesses: interests)));
  }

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
