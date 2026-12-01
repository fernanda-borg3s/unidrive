import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/admin_models.dart';

/// Lançada quando o usuário não tem perfil de administrador (HTTP 403).
class AdminAccessException implements Exception {
  const AdminAccessException();
}

/// Acesso aos indicadores do painel do administrador.
class AdminService {
  const AdminService();

  Future<DashboardData> fetchDashboard(DashboardFilter filter) async {
    // A RPC `admin_dashboard` valida o perfil via RLS/SECURITY DEFINER.
    // Esconder o botão no app não protege os dados: o banco é a autoridade.
    try {
      final end = filter.period.end;
      final result = await SupabaseConfig.client.rpc(
        'admin_dashboard',
        params: {
          'p_from': filter.period.start.toIso8601String(),
          'p_to': DateTime(
            end.year,
            end.month,
            end.day,
            23,
            59,
            59,
          ).toIso8601String(),
          'p_campus': filter.campus == 'Todos' ? null : filter.campus,
          'p_shift': filter.shift == 'Todos' ? null : filter.shift,
        },
      );

      // A RPC retorna um jsonb (objeto). Alguns clientes embalam o resultado
      // em uma lista de uma posição, então os dois formatos são aceitos.
      final raw = result is List
          ? (result.isEmpty ? null : result.first)
          : result;
      if (raw is Map<String, dynamic>) return DashboardData.fromJson(raw);
      if (raw is Map) {
        return DashboardData.fromJson(Map<String, dynamic>.from(raw));
      }
      // Banco sem dados: o painel mostra zeros em vez de valores fictícios.
      return DashboardData.fromJson(const {});
    } on PostgrestException catch (error) {
      if (error.code == '42501' || error.code == 'PGRST301') {
        throw const AdminAccessException();
      }
      rethrow;
    }
  }
}