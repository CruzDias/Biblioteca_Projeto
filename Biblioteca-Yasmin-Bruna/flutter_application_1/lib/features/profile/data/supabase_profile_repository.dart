// =============================================================================
// supabase_profile_repository.dart — guardar o perfil
// =============================================================================
// Usa duas partes do Supabase:
//   - a base de dados (tabela `pessoas`) para os textos;
//   - o Storage (como um disco na internet) para a fotografia.
// Na tabela guarda-se só o CAMINHO da fotografia, não a imagem.
// =============================================================================

import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../readers/domain/reader.dart';
import '../domain/profile.dart';
import '../domain/profile_repository.dart';

/// Perfil guardado no Supabase: dados na tabela `pessoas` e fotografia no
/// "bucket" privado `fotos`. Cada pessoa só mexe nos seus (regras RLS).
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  static const _bucket = 'fotos';

  // Um `get` privado: evita repetir esta verificação em cada método.
  /// Identificador da conta com sessão iniciada.
  String get _userId {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw const ProfileFailure('Inicie sessão novamente.');
    return id;
  }

  @override
  Future<Profile> load() async {
    try {
      final row = await _client
          .from('pessoas')
          .select(
            'nome, email, telemovel, morada, numero_leitor, foto, interesses',
          )
          .eq('auth_id', _userId)
          .maybeSingle();
      if (row == null) {
        throw const ProfileFailure('Não encontrámos o seu perfil.');
      }
      // Cada `?? ''` troca um valor vazio da base de dados (null) por texto vazio.
      return Profile(
        nome: (row['nome'] as String?) ?? '',
        email: (row['email'] as String?) ?? '',
        telemovel: (row['telemovel'] as String?) ?? '',
        morada: (row['morada'] as String?) ?? '',
        numeroLeitor: (row['numero_leitor'] as num?)?.toInt(),
        fotoPath: row['foto'] as String?,
        interesses: Reader.parseInterests(row['interesses']),
      );
    } on PostgrestException {
      throw const ProfileFailure('Não foi possível carregar o perfil.');
    }
  }

  @override
  Future<void> save(Profile profile) => _update({
    'nome': profile.nome,
    'telemovel': profile.telemovel,
    'morada': profile.morada,
    // A coluna é de texto: os interesses ficam separados por vírgulas.
    'interesses': profile.interesses.join(','),
  });

  @override
  Future<String> uploadPhoto(Uint8List bytes, String extension) async {
    // O número com os milissegundos torna o nome do ficheiro único.
    // A primeira pasta é o id da conta: é o que as regras de segurança usam
    // para saber de quem é o ficheiro.
    final path =
        '$_userId/foto_${DateTime.now().millisecondsSinceEpoch}.$extension';
    final type = extension == 'jpg' ? 'jpeg' : extension;
    try {
      await _client.storage
          .from(_bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: 'image/$type'),
          );
    } on StorageException {
      throw const ProfileFailure('Não foi possível enviar a fotografia.');
    }
    await _update({'foto': path});
    return path;
  }

  @override
  Future<String?> photoUrl(String path) async {
    try {
      // Válido durante 1 hora.
      return await _client.storage.from(_bucket).createSignedUrl(path, 3600);
    } on StorageException {
      return null; // Sem fotografia legível: a página mostra as iniciais.
    }
  }

  // Usado tanto para guardar os dados como o caminho da fotografia.
  @override
  Future<void> deleteAccount() async {
    const failure = ProfileFailure('Não foi possível eliminar a conta.');
    try {
      // 1. Fotografias primeiro, enquanto a conta ainda existe. Cada troca de
      //    fotografia cria um ficheiro novo, por isso apagamos a pasta toda.
      final bucket = _client.storage.from(_bucket);
      final folder = _userId;
      final files = await bucket.list(path: folder);
      if (files.isNotEmpty) {
        final removed = await bucket.remove([
          for (final file in files) '$folder/${file.name}',
        ]);
        // Se as permissões recusarem, não há erro: só não apaga. Confirmamos.
        if (removed.length < files.length) throw failure;
      }
      // 2. `rpc` = chamar uma função que vive na base de dados.
      await _client.rpc<void>('eliminar_a_minha_conta');
    } on StorageException {
      throw failure;
    } on PostgrestException {
      throw failure;
    }
  }

  /// Atualiza a própria linha. O `.select()` confirma que algo mudou mesmo:
  /// se as permissões recusarem, não vem nenhuma linha.
  Future<void> _update(Map<String, Object?> values) async {
    const failure = ProfileFailure('Não foi possível guardar as alterações.');
    try {
      final rows = await _client
          .from('pessoas')
          .update(values)
          .eq('auth_id', _userId)
          .select('auth_id');
      if (rows.isEmpty) throw failure;
    } on PostgrestException {
      throw failure;
    }
  }
}
