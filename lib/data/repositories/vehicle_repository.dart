import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';
import '../models/vehicle.dart';

/// Acesso aos veículos do motorista (`public.vehicles`).
class VehicleRepository {
  const VehicleRepository();

  SupabaseClient get _client => SupabaseConfig.client;

  /// Id do usuário autenticado (mesmo valor usado como `user_id` no banco).
  String get currentUserId {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw StateError('É preciso estar autenticado para gerenciar veículos.');
    }
    return id;
  }

  String get _currentUserId => currentUserId;

  Future<bool> hasVehicle() async {
    final rows = await _client
        .from('vehicles')
        .select('id')
        .eq('user_id', _currentUserId)
        .limit(1);
    return rows.isNotEmpty;
  }

  Future<List<Vehicle>> listMine() async {
    final rows = await _client
        .from('vehicles')
        .select()
        .eq('user_id', _currentUserId)
        .order('created_at', ascending: false);
    return rows.map(Vehicle.fromMap).toList();
  }

  /// Veículo do usuário logado, ou `null` quando ainda não há cadastro.
  Future<Vehicle?> findByCurrentUser() async {
    final vehicles = await listMine();
    return vehicles.isEmpty ? null : vehicles.first;
  }

  /// Uma placa por usuário: `upsert` atualiza o veículo existente.
  Future<void> save(Vehicle vehicle) async {
    await _client.from('vehicles').upsert(
          vehicle.toMap(),
          onConflict: 'user_id,plate',
        );
  }
}
