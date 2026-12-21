// =============================================================================
// profile_repository.dart — o contrato do perfil
// =============================================================================
// `Uint8List` = lista de bytes, ou seja, o conteúdo do ficheiro da fotografia.
// =============================================================================

import 'dart:typed_data';

import 'profile.dart';

/// Erro com uma mensagem já pronta a mostrar à pessoa.
class ProfileFailure implements Exception {
  const ProfileFailure(this.message);

  final String message;
}

/// O que a app precisa de fazer com o perfil. A página e o Cubit só
/// conhecem esta interface; a implementação com Supabase está em `data/`.
abstract interface class ProfileRepository {
  /// Lê o perfil de quem tem sessão iniciada.
  Future<Profile> load();

  /// Guarda nome, telemóvel, morada e interesses.
  Future<void> save(Profile profile);

  /// Envia uma fotografia nova e devolve o caminho onde ficou guardada.
  Future<String> uploadPhoto(Uint8List bytes, String extension);

  /// Endereço temporário para mostrar a fotografia (o ficheiro é privado).
  Future<String?> photoUrl(String path);

  /// RF-05: apaga as fotografias, os dados pessoais e a conta. Não há volta.
  Future<void> deleteAccount();
}
