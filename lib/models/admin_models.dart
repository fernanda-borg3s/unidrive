import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Formatação
// ---------------------------------------------------------------------------

/// 0.1234 -> "12,3%"
String formatPct(double v) =>
    '${(v * 100).toStringAsFixed(1).replaceAll('.', ',')}%';

/// 12345 -> "12.345"
String formatInt(int v) => v
    .toString()
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

/// DateTime -> "dd/mm/aaaa"
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/${d.year}';

// ---------------------------------------------------------------------------
// Filtros
// ---------------------------------------------------------------------------

class DashboardFilter {
  const DashboardFilter({
    required this.periodLabel,
    required this.period,
    this.campus = 'Todos',
    this.shift = 'Todos',
  });

  /// Atalhos de período -> quantidade de dias.
  static const presetDays = {'7 dias': 7, '30 dias': 30, '90 dias': 90};
  static const customLabel = 'Personalizado';

  static const shiftOptions = ['Todos', 'Matutino', 'Vespertino', 'Noturno'];

  // TODO(API): carregar a lista de campi do backend.
  static const campusOptions = ['Todos', 'Guará', 'Asa Norte', 'Taguatinga'];

  final String periodLabel; // "7 dias", "30 dias", "90 dias" ou "Personalizado"
  final DateTimeRange period;
  final String campus; // "Todos" = sem filtro
  final String shift; // "Todos" = sem filtro

  factory DashboardFilter.initial() => DashboardFilter.preset('30 dias');

  factory DashboardFilter.preset(
    String label, {
    String campus = 'Todos',
    String shift = 'Todos',
  }) {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day);
    final days = presetDays[label] ?? 30;
    return DashboardFilter(
      periodLabel: label,
      period: DateTimeRange(
        start: end.subtract(Duration(days: days - 1)),
        end: end,
      ),
      campus: campus,
      shift: shift,
    );
  }

  DashboardFilter copyWith({
    String? periodLabel,
    DateTimeRange? period,
    String? campus,
    String? shift,
  }) {
    return DashboardFilter(
      periodLabel: periodLabel ?? this.periodLabel,
      period: period ?? this.period,
      campus: campus ?? this.campus,
      shift: shift ?? this.shift,
    );
  }
}

// ---------------------------------------------------------------------------
// Dados do dashboard
// ---------------------------------------------------------------------------

/// Contagem por status (usada para solicitações e para caronas).
class StatusCount {
  const StatusCount({
    required this.completed,
    required this.canceled,
    required this.noMatch,
  });

  final int completed; // concluídas
  final int canceled; // canceladas
  final int noMatch; // sem combinação

  int get total => completed + canceled + noMatch;
  double get cancelRate => total == 0 ? 0 : canceled / total;
  double get noMatchRate => total == 0 ? 0 : noMatch / total;
  double get completedRate => total == 0 ? 0 : completed / total;
}

/// Frequência de uma rota (origem > destino).
class RouteStat {
  const RouteStat({
    required this.origin,
    required this.destination,
    required this.requests,
    required this.rides,
  });

  final String origin;
  final String destination;
  final int requests; // solicitações (demanda)
  final int rides; // caronas oferecidas (oferta)

  String get label => '$origin > $destination';
  int get total => requests + rides;

  /// Demanda menos oferta (positivo = falta oferta).
  int get gap => requests - rides;
}

/// Solicitações e caronas por turno.
class ShiftStat {
  const ShiftStat({
    required this.label,
    required this.requests,
    required this.rides,
    required this.noMatch,
  });

  final String label; // Matutino, Vespertino, Noturno
  final int requests;
  final int rides;
  final int noMatch; // solicitações sem combinação

  double get noMatchRate => requests == 0 ? 0 : noMatch / requests;
}

/// Solicitações e caronas por faixa de horário (ex.: "18h").
class TimeBucket {
  const TimeBucket({
    required this.label,
    required this.requests,
    required this.rides,
  });

  final String label;
  final int requests;
  final int rides;
}

/// Frequência por campus.
class CampusStat {
  const CampusStat({
    required this.campus,
    required this.requests,
    required this.rides,
    required this.canceledRequests,
  });

  final String campus;
  final int requests;
  final int rides;
  final int canceledRequests;

  double get cancelRate => requests == 0 ? 0 : canceledRequests / requests;
}

/// Denúncias e reclamações de um motorista.
class DriverReportStat {
  const DriverReportStat({
    required this.name,
    required this.rides,
    required this.reports,
    required this.complaints,
  });

  final String name;
  final int rides; // caronas realizadas no período
  final int reports; // denúncias
  final int complaints; // reclamações

  int get incidents => reports + complaints;
  double get rate => rides == 0 ? 0 : incidents / rides;
}

/// Motivo de denúncia/reclamação.
class ReportReason {
  const ReportReason({required this.label, required this.count});

  final String label;
  final int count;
}

class DashboardData {
  const DashboardData({
    required this.requests,
    required this.rides,
    required this.routes,
    required this.shifts,
    required this.timeBuckets,
    required this.campuses,
    required this.drivers,
    required this.reasons,
    required this.reportsTotal,
    required this.complaintsTotal,
  });

  /// Taxa de ocorrências a partir da qual o motorista merece revisão.
  static const riskThreshold = 0.15;

  final StatusCount requests;
  final StatusCount rides;
  final List<RouteStat> routes;
  final List<ShiftStat> shifts;
  final List<TimeBucket> timeBuckets;
  final List<CampusStat> campuses;
  final List<DriverReportStat> drivers; // ranking (pode ser só os principais)
  final List<ReportReason> reasons;
  final int reportsTotal; // total de denúncias (todos os motoristas)
  final int complaintsTotal; // total de reclamações

  // ---- Indicadores calculados --------------------------------------------

  /// Cancelamentos (solicitações + caronas) sobre o total de ambas.
  double get cancellationRate {
    final total = requests.total + rides.total;
    return total == 0 ? 0 : (requests.canceled + rides.canceled) / total;
  }

  /// Denúncias + reclamações por carona concluída.
  double get incidentRate =>
      rides.completed == 0 ? 0 : (reportsTotal + complaintsTotal) / rides.completed;

  double get reportRate =>
      rides.completed == 0 ? 0 : reportsTotal / rides.completed;

  double get complaintRate =>
      rides.completed == 0 ? 0 : complaintsTotal / rides.completed;

  TimeBucket? get peakBucket => timeBuckets.isEmpty
      ? null
      : timeBuckets.reduce((a, b) => a.requests >= b.requests ? a : b);

  ShiftStat? get peakShift => shifts.isEmpty
      ? null
      : shifts.reduce((a, b) => a.requests >= b.requests ? a : b);

  /// Conclusões automáticas que ajudam a tomar decisões.
  List<String> get insights {
    final out = <String>[];

    final bucket = peakBucket;
    final shift = peakShift;
    if (bucket != null && shift != null && requests.total > 0) {
      out.add(
        'O pico de solicitações é na faixa das ${bucket.label} '
        '(${formatPct(bucket.requests / requests.total)} do total) e o turno '
        'mais procurado é o ${shift.label}.',
      );
    }

    if (shifts.isNotEmpty) {
      final worst =
          shifts.reduce((a, b) => a.noMatchRate >= b.noMatchRate ? a : b);
      out.add(
        'O turno ${worst.label} tem a maior taxa de solicitações sem '
        'combinação (${formatPct(worst.noMatchRate)}). Incentivar motoristas '
        'nesse horário reduz a demanda perdida.',
      );
    }

    final deficit = routes.where((r) => r.gap > 0).toList()
      ..sort((a, b) => b.gap.compareTo(a.gap));
    if (deficit.isNotEmpty) {
      out.add(
        'Na rota ${deficit.first.label} a demanda supera a oferta em '
        '${formatInt(deficit.first.gap)} solicitações.',
      );
    }

    if (campuses.isNotEmpty) {
      final c = campuses.reduce((a, b) => a.cancelRate >= b.cancelRate ? a : b);
      out.add(
        'O campus ${c.campus} tem a maior taxa de cancelamento de '
        'solicitações (${formatPct(c.cancelRate)}).',
      );
    }

    final risky = drivers.where((d) => d.rate >= riskThreshold).toList();
    if (risky.isNotEmpty) {
      out.add(
        '${risky.length} motorista(s) com taxa de ocorrências igual ou acima '
        'de ${formatPct(riskThreshold)}: ${risky.map((d) => d.name).join(', ')}. '
        'Recomenda-se revisão.',
      );
    }

    return out;
  }

  /// Constrói os indicadores a partir do JSON devolvido pela RPC
  /// `public.admin_dashboard` (vide migrations do Supabase).
  factory DashboardData.fromJson(Map<String, dynamic> json) {
    int count(Object? value) => value is num ? value.toInt() : 0;
    List<dynamic> items(String key) =>
        json[key] is List ? json[key] as List<dynamic> : const [];

    StatusCount status(String key) {
      final raw = json[key];
      if (raw is! Map) return const StatusCount(completed: 0, canceled: 0, noMatch: 0);
      return StatusCount(
        completed: count(raw['completed']),
        canceled: count(raw['canceled']),
        noMatch: count(raw['no_match']),
      );
    }

    return DashboardData(
      requests: status('requests'),
      rides: status('rides'),
      routes: items('routes').whereType<Map>().map((r) => RouteStat(
            origin: r['origin']?.toString() ?? '',
            destination: r['destination']?.toString() ?? '',
            requests: count(r['requests']),
            rides: count(r['rides']),
          )).toList(),
      shifts: items('shifts').whereType<Map>().map((s) => ShiftStat(
            label: s['label']?.toString() ?? '',
            requests: count(s['requests']),
            rides: count(s['rides']),
            noMatch: count(s['no_match']),
          )).toList(),
      timeBuckets: items('time_buckets').whereType<Map>().map((b) => TimeBucket(
            label: b['label']?.toString() ?? '',
            requests: count(b['requests']),
            rides: count(b['rides']),
          )).toList(),
      campuses: items('campuses').whereType<Map>().map((c) => CampusStat(
            campus: c['campus']?.toString() ?? '',
            requests: count(c['requests']),
            rides: count(c['rides']),
            canceledRequests: count(c['canceled_requests']),
          )).toList(),
      drivers: items('drivers').whereType<Map>().map((d) => DriverReportStat(
            name: d['name']?.toString() ?? '',
            rides: count(d['rides']),
            reports: count(d['reports']),
            complaints: count(d['complaints']),
          )).toList(),
      reasons: items('reasons').whereType<Map>().map((r) => ReportReason(
            label: r['label']?.toString() ?? '',
            count: count(r['count']),
          )).toList(),
      reportsTotal: count(json['reports_total']),
      complaintsTotal: count(json['complaints_total']),
    );
  }
}