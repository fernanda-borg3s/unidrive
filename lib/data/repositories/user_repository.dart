import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../models/profile.dart';

/// Acesso à tabela `public.profiles`.
///
/// A RLS do banco continua sendo a autoridade de segurança: um usuário só
/// lê/atualiza o próprio perfil; administradores podem ler todos.
class ProfileRepository {
  const ProfileRepository();

  SupabaseClient get _client => SupabaseConfig.client;

  /// Perfil do usuário autenticado, ou `null` se ainda não existir.
  Future<Profile?> getCurrent() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    return getById(userId);
  }

  Future<Profile?> getById(String userId) async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    return row == null ? null : Profile.fromMap(row);
  }

  /// Atualiza o perfil. Não envia `id`, `role` nem `created_at`.
  Future<void> update(Profile profile) async {
    await _client
        .from('profiles')
        .update(profile.toUpdateMap())
        .eq('id', profile.id);
  }

  /// Listagem restrita pela RLS (administradores veem todos os perfis).
  Future<List<Profile>> list({int limit = 50}) async {
    final rows = await _client
        .from('profiles')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);

    return rows.map(Profile.fromMap).toList();
  }
}
