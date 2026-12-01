import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../../models/ride_models.dart';
import '../models/ride.dart';

/// Acesso às caronas/solicitações (`public.rides`).
class RideRepository {
  const RideRepository();

  SupabaseClient get _client => SupabaseConfig.client;

  String get _currentUserId {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw StateError('É preciso estar autenticado para criar uma carona.');
    }
    return id;
  }

  /// Id do usuário autenticado, ou `null` quando não há sessão.
  String? get currentUserId => _client.auth.currentUser?.id;

  /// `true` quando a oferta foi criada pelo próprio usuário autenticado.
  bool isOwnOffer(Ride ride) =>
      ride.kind == 'offer' && ride.userId == currentUserId;

  /// Cria uma solicitação de carona e devolve o id gerado pelo banco.
  Future<String> createRequest({
    required String origin,
    required String destination,
    double? originLat,
    double? originLng,
    double? destinationLat,
    double? destinationLng,
    required int seats,
    required double price,
    DateTime? departsAt,
  }) {
    return _insert(
      Ride(
        userId: _currentUserId,
        kind: 'request',
        origin: origin,
        destination: destination,
        originLat: originLat,
        originLng: originLng,
        destinationLat: destinationLat,
        destinationLng: destinationLng,
        seats: seats,
        price: price,
        departsAt: departsAt,
      ),
    );
  }

  /// Ofertas abertas cuja origem OU destino se parecem com [origin] ou
  /// [destination]. Usado pela tela "Selecionar Endereço".
  Future<List<Ride>> searchAvailableMatches(
    String origin,
    String destination,
  ) async {
    final terms = <String>{
      _cleanTerm(origin),
      _cleanTerm(destination),
    }..removeWhere((t) => t.isEmpty);

    if (terms.isEmpty) return listAvailable();

    // PostgREST: `or` com expressões `campo.ilike.*texto*`.
    final filter = terms
        .map((t) => 'origin.ilike.*$t*,destination.ilike.*$t*')
        .join(',');

    final userId = currentUserId;
    final query = _client
        .from('rides')
        .select()
        .eq('kind', 'offer')
        .eq('status', 'open')
        .or(filter);
    final rows = userId == null
        ? await query.order('created_at', ascending: false).limit(20)
        : await query
            .neq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(20);
    return rows
        .map(Ride.fromMap)
        .where(_isNotExpired)
        .where((ride) => !isOwnOffer(ride))
        .toList();
  }

  /// Remove caracteres especiais que quebrariam a expressão do PostgREST.
  String _cleanTerm(String value) =>
      value.replaceAll(RegExp(r'[,()*%\\]'), ' ').trim().toLowerCase();

  /// Cria uma oferta de carona (motorista).
  Future<String> createOffer({
    required String origin,
    required String destination,
    double? originLat,
    double? originLng,
    double? destinationLat,
    double? destinationLng,
    required int seats,
    required double price,
    DateTime? departsAt,
  }) {
    return _insert(
      Ride(
        userId: _currentUserId,
        kind: 'offer',
        origin: origin,
        destination: destination,
        originLat: originLat,
        originLng: originLng,
        destinationLat: destinationLat,
        destinationLng: destinationLng,
        seats: seats,
        price: price,
        departsAt: departsAt,
      ),
    );
  }

  Future<String> _insert(Ride ride) async {
    final rows = await _client
        .from('rides')
        .insert(ride.toMap())
        .select('id')
        .single();
    return rows['id'] as String;
  }

  /// Todas as caronas/solicitações do usuário atual (alimenta o Histórico).
  Future<List<Ride>> listMyRides({int limit = 100}) async {
    final rows = await _client
        .from('rides')
        .select()
        .eq('user_id', _currentUserId)
        .order('created_at', ascending: false)
        .limit(limit);
    return rows.map(Ride.fromMap).toList();
  }

  Future<Ride?> getById(String id) async {
    final row = await _client
        .from('rides')
        .select()
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : Ride.fromMap(row);
  }

  /// Caronas abertas oferecidas por outros motoristas (alimenta "Descubra").
  ///
  /// Ofertas com data/hora de partida já ultrapassada não podem mais ser
  /// solicitadas e ficam de fora da listagem.
  Future<List<Ride>> listAvailable({int limit = 20}) async {
    final userId = currentUserId;
    final query = _client
        .from('rides')
        .select()
        .eq('kind', 'offer')
        .eq('status', 'open');
    final rows = userId == null
        ? await query.order('created_at', ascending: false).limit(limit)
        : await query
            .neq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(limit);
    return rows
        .map(Ride.fromMap)
        .where(_isNotExpired)
        .where((ride) => !isOwnOffer(ride))
        .toList();
  }

  bool _isNotExpired(Ride ride) =>
      ride.departsAt == null || ride.departsAt!.isAfter(DateTime.now());

  Future<void> cancel(String id) async {
    await _client
        .from('rides')
        .update({'status': 'canceled'})
        .eq('id', id)
        .eq('user_id', _currentUserId);
  }

  /// Exclui uma carona do usuário (usado pelas caronas expiradas).
  Future<void> delete(String id) async {
    await _client
        .from('rides')
        .delete()
        .eq('id', id)
        .eq('user_id', _currentUserId);
  }

  /// Busca os dados públicos do motorista e do veículo via RPC SECURITY DEFINER
  /// (a RLS de profiles/vehicles não permite leitura direta de outro usuário).
  Future<DriverDetails> getDriverDetails(String driverId) async {
    final data = await _client.rpc(
      'get_driver_details',
      params: {'p_driver_id': driverId},
    );
    return DriverDetails.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
