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
      final rows = await SupabaseConfig.client.rpc(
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

      if (rows.isEmpty) return _mock();
      final raw = rows.first;
      if (raw is Map<String, dynamic>) return DashboardData.fromJson(raw);
      if (raw is Map) {
        return DashboardData.fromJson(Map<String, dynamic>.from(raw));
      }
      return _mock();
    } on PostgrestException catch (error) {
      if (error.code == '42501' || error.code == 'PGRST301') {
        throw const AdminAccessException();
      }
      // RPC ainda não aplicada: mantém o painel demonstrativo disponível.
      return _mock();
    } catch (_) {
      return _mock();
    }
  }

  // DADOS DE EXEMPLO — apague quando integrar a API.
  DashboardData _mock() => const DashboardData(
        requests: StatusCount(completed: 842, canceled: 196, noMatch: 134),
        rides: StatusCount(completed: 790, canceled: 88, noMatch: 52),
        routes: [
          RouteStat(
              origin: 'Guará',
              destination: 'UnDF',
              requests: 320,
              rides: 250),
          RouteStat(
              origin: 'Taguatinga',
              destination: 'UnDF',
              requests: 260,
              rides: 190),
          RouteStat(
              origin: 'Asa Norte',
              destination: 'UnDF',
              requests: 210,
              rides: 205),
          RouteStat(
              origin: 'Águas Claras',
              destination: 'UnDF',
              requests: 180,
              rides: 140),
          RouteStat(
              origin: 'Planaltina',
              destination: 'UnDF',
              requests: 120,
              rides: 95),
          RouteStat(
              origin: 'Cidade Ocidental',
              destination: 'UnDF',
              requests: 82,
              rides: 50),
        ],
        shifts: [
          ShiftStat(label: 'Matutino', requests: 310, rides: 280, noMatch: 22),
          ShiftStat(
              label: 'Vespertino', requests: 240, rides: 190, noMatch: 38),
          ShiftStat(label: 'Noturno', requests: 622, rides: 460, noMatch: 74),
        ],
        timeBuckets: [
          TimeBucket(label: '06h', requests: 70, rides: 60),
          TimeBucket(label: '08h', requests: 150, rides: 130),
          TimeBucket(label: '10h', requests: 60, rides: 50),
          TimeBucket(label: '12h', requests: 130, rides: 110),
          TimeBucket(label: '14h', requests: 110, rides: 80),
          TimeBucket(label: '16h', requests: 140, rides: 120),
          TimeBucket(label: '18h', requests: 300, rides: 230),
          TimeBucket(label: '20h', requests: 150, rides: 110),
          TimeBucket(label: '22h', requests: 62, rides: 40),
        ],
        campuses: [
          CampusStat(
              campus: 'Guará',
              requests: 480,
              rides: 390,
              canceledRequests: 82),
          CampusStat(
              campus: 'Asa Norte',
              requests: 390,
              rides: 320,
              canceledRequests: 64),
          CampusStat(
              campus: 'Taguatinga',
              requests: 302,
              rides: 220,
              canceledRequests: 50),
        ],
        drivers: [
          DriverReportStat(
              name: 'Sergio Ramasis', rides: 62, reports: 1, complaints: 3),
          DriverReportStat(
              name: 'Marcos Lima', rides: 48, reports: 3, complaints: 5),
          DriverReportStat(
              name: 'Carla Souza', rides: 71, reports: 0, complaints: 1),
          DriverReportStat(
              name: 'João Pereira', rides: 39, reports: 2, complaints: 4),
          DriverReportStat(
              name: 'Paula Mendes', rides: 55, reports: 0, complaints: 2),
          DriverReportStat(
              name: 'Rafael Costa', rides: 44, reports: 4, complaints: 6),
        ],
        reasons: [
          ReportReason(label: 'Atraso ou não comparecimento', count: 12),
          ReportReason(label: 'Cancelamento em cima da hora', count: 11),
          ReportReason(label: 'Comportamento inadequado', count: 9),
          ReportReason(label: 'Direção perigosa', count: 7),
          ReportReason(label: 'Veículo diferente do cadastrado', count: 4),
        ],
        reportsTotal: 14,
        complaintsTotal: 29,
      );
}