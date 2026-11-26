import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/button/wide_button.dart';
import '../components/trip_details.dart'; // Trip e TripCard
import '../data/models/ride.dart';
import '../data/repositories/ride_repository.dart';
import '../models/ride_models.dart';
import '../theme/app_colors.dart';
import 'ride_details.dart';
import 'solicitar_nova_carona.dart';

String _dateLabel(DateTime? at) {
  if (at == null) return 'Data a combinar';
  return '${at.day.toString().padLeft(2, '0')}/'
      '${at.month.toString().padLeft(2, '0')}/${at.year}';
}

String _timeLabel(DateTime? at) {
  if (at == null) return '--:--';
  return '${at.hour.toString().padLeft(2, '0')}:'
      '${at.minute.toString().padLeft(2, '0')}';
}

class Historico extends StatefulWidget {
  const Historico({super.key});

  @override
  State<Historico> createState() => _HistoricoState();
}

class _HistoricoState extends State<Historico>
    with SingleTickerProviderStateMixin {
  static const _tabs = [
    'Solicitadas',
    'Oferecidas',
    'Concluídas',
    'Canceladas',
  ];

  final RideRepository _rides = const RideRepository();
  late final TabController _tabController;

  List<Ride> _solicitadas = [];
  List<Ride> _oferecidas = [];
  List<Ride> _concluidas = [];
  List<Ride> _canceladas = [];
  final Map<String, DriverDetails> _drivers = {};

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _loadHistory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory({bool showLoader = true}) async {
    if (showLoader) setState(() => _loading = true);
    setState(() => _error = null);

    try {
      List<Ride> rides;
      try {
        rides = await _rides.listMyRides();
      } catch (_) {
        // Sem sessão/API indisponível: mantém os dados de exemplo visíveis.
        rides = _mockRides();
      }
      if (rides.isEmpty) rides = _mockRides();

      // Motorista/veículo das corridas concluídas (via RPC SECURITY DEFINER).
      final drivers = <String, DriverDetails>{
        'mock-driver': const DriverDetails(
          driverName: 'Marcos Lima',
          vehicleType: 'Carro',
          brand: 'Toyota',
          color: 'Prata',
          plate: 'DF1-2B34',
        ),
      };
      for (final ride in rides.where((r) => r.status == 'completed')) {
        final driverId = ride.kind == 'offer' ? ride.userId : ride.driverId;
        if (driverId == null || driverId.startsWith('mock-')) continue;
        try {
          drivers[driverId] = await _rides.getDriverDetails(driverId);
        } catch (_) {
          // Mantém os dados padrão caso a RPC ainda não esteja aplicada.
        }
      }

      if (!mounted) return;
      setState(() {
        _drivers
          ..clear()
          ..addAll(drivers);
        _solicitadas = rides.where((r) => r.kind == 'request' && !_finished(r)).toList();
        _oferecidas = rides.where((r) => r.kind == 'offer' && !_finished(r)).toList();
        _concluidas = rides.where((r) => r.status == 'completed').toList();
        _canceladas = rides.where((r) => r.status == 'canceled').toList();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Não foi possível carregar o histórico.');
    } finally {
      if (showLoader && mounted) setState(() => _loading = false);
    }
  }

  bool _finished(Ride ride) =>
      ride.status == 'completed' || ride.status == 'canceled';

  DriverDetails _driverFor(Ride ride) {
    final driverId = ride.kind == 'offer' ? ride.userId : ride.driverId;
    if (driverId == null) return const DriverDetails();
    return _drivers[driverId] ?? const DriverDetails();
  }

  /// Abre os detalhes da carona com as ações adequadas ao histórico.
  void _openDetails(Ride ride, RideDetailsMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RideDetailsScreen(ride: ride, mode: mode),
      ),
    );
  }

  /// Abre "Solicitar nova carona" levando apenas origem e destino.
  void _onRebook(Ride ride) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SolicitarNovaCarona(
          origin: PlaceItem(
            name: ride.origin,
            address: ride.origin,
            lat: ride.originLat,
            lng: ride.originLng,
          ),
          destination: PlaceItem(
            name: ride.destination,
            address: ride.destination,
            lat: ride.destinationLat,
            lng: ride.destinationLng,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          'Histórico',
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? _buildError()
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildRideList(
                            _solicitadas,
                            'Nenhuma carona solicitada ainda.',
                            buttonLabel: 'Conferir',
                            onAction: (ride) =>
                                _openDetails(ride, RideDetailsMode.request),
                          ),
                          _buildRideList(
                            _oferecidas,
                            'Nenhuma carona oferecida ainda.',
                            buttonLabel: 'Reagendar',
                            onAction: _onRebook,
                          ),
                          _buildCompletedList(
                            _concluidas,
                            buttonLabel: 'Conferir',
                            onAction: (ride) =>
                                _openDetails(ride, RideDetailsMode.history),
                          ),
                          _buildRideList(
                            _canceladas,
                            'Nenhuma carona cancelada ainda.',
                            buttonLabel: 'Conferir',
                            onAction: (ride) =>
                                _openDetails(ride, RideDetailsMode.history),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 0.6),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.colorPrimary,
        unselectedLabelColor: AppColors.subtitle,
        labelStyle: GoogleFonts.montserrat(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.montserrat(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: AppColors.colorPrimary, width: 3),
          insets: EdgeInsets.symmetric(horizontal: 20),
        ),
        tabs: const [
          Tab(text: 'Solicitadas'),
          Tab(text: 'Oferecidas'),
          Tab(text: 'Concluídas'),
          Tab(text: 'Canceladas'),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _error!,
            style: GoogleFonts.montserrat(color: AppColors.subtitle),
          ),
          TextButton(
            onPressed: () => _loadHistory(),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }

  Widget _buildRideList(
    List<Ride> rides,
    String emptyMessage, {
    required String buttonLabel,
    required void Function(Ride) onAction,
  }) {
    return RefreshIndicator(
      onRefresh: () => _loadHistory(showLoader: false),
      child: ListView(
        // Espaço no fim para a lista não ficar atrás da barra inferior.
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          if (rides.isEmpty) _emptyState(emptyMessage),
          for (final ride in rides)
            TripCard(
              trip: Trip(
                title: '${ride.origin} → p/ ',
                location: ride.destination,
                date: _dateLabel(ride.departsAt ?? ride.createdAt),
                time: _timeLabel(ride.departsAt ?? ride.createdAt),
                price: formatBRL(ride.price),
              ),
              buttonLabel: buttonLabel,
              onCheck: () => onAction(ride),
            ),
        ],
      ),
    );
  }

  Widget _buildCompletedList(
    List<Ride> rides, {
    required String buttonLabel,
    required void Function(Ride) onAction,
  }) {
    return RefreshIndicator(
      onRefresh: () => _loadHistory(showLoader: false),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          if (rides.isEmpty)
            _emptyState('Nenhuma corrida concluída ainda.'),
          for (final ride in rides)
            _CompletedRideCard(
              ride: ride,
              driver: _driverFor(ride),
              buttonLabel: buttonLabel,
              onAction: () => onAction(ride),
            ),
        ],
      ),
    );
  }

  Widget _emptyState(String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(color: AppColors.subtitle),
        ),
      ),
    );
  }

  // DADOS DE EXEMPLO — usados enquanto não há corridas salvas no banco.
  List<Ride> _mockRides() => [
        Ride(
          id: 'mock-1',
          userId: 'mock-user',
          kind: 'request',
          origin: 'DF - Guará II',
          destination: 'UnDF - Lago Norte',
          seats: 1,
          price: 18,
          status: 'open',
          departsAt: DateTime(2026, 10, 12, 15),
        ),
        Ride(
          id: 'mock-2',
          userId: 'mock-user',
          kind: 'offer',
          origin: 'UnDF - Lago Norte',
          destination: 'Águas Claras - DF',
          seats: 3,
          price: 25,
          status: 'matched',
          departsAt: DateTime(2026, 10, 13, 8, 30),
        ),
        Ride(
          id: 'mock-3',
          userId: 'mock-user',
          kind: 'request',
          origin: 'DF - Q. 105, Águas Claras',
          destination: 'UnDF - Lago Norte',
          originLat: -15.83,
          originLng: -48.07,
          destinationLat: -15.72,
          destinationLng: -47.87,
          seats: 1,
          price: 25,
          status: 'completed',
          departsAt: DateTime(2026, 10, 10, 20),
          driverId: 'mock-driver',
        ),
        Ride(
          id: 'mock-4',
          userId: 'mock-user',
          kind: 'request',
          origin: 'DF - Planaltina',
          destination: 'UnDF - Lago Norte',
          seats: 1,
          price: 37,
          status: 'canceled',
          departsAt: DateTime(2026, 10, 13, 12),
        ),
      ];
}

/// Cartão de uma corrida concluída com origem, destino, data, hora, valor pago
/// e dados de motorista/veículo.
class _CompletedRideCard extends StatelessWidget {
  const _CompletedRideCard({
    required this.ride,
    required this.driver,
    required this.buttonLabel,
    required this.onAction,
  });

  final Ride ride;
  final DriverDetails driver;
  final String buttonLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final at = ride.departsAt ?? ride.createdAt;
    final small = GoogleFonts.montserrat(
      fontSize: 12,
      color: AppColors.subtitle,
    );
    final value = GoogleFonts.montserrat(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.text,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle,
                size: 20,
                color: AppColors.colorGreen,
              ),
              const SizedBox(width: 6),
              Text(
                'Corrida concluída',
                style: GoogleFonts.montserrat(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.colorGreen,
                ),
              ),
              const Spacer(),
              Text(_dateLabel(at), style: small),
            ],
          ),
          const SizedBox(height: 12),
          _addressRow(
            icon: Icons.radio_button_checked,
            iconColor: AppColors.colorGreen,
            label: 'Endereço de origem',
            address: ride.origin,
            small: small,
            value: value,
          ),
          const SizedBox(height: 8),
          _addressRow(
            icon: Icons.location_on,
            iconColor: AppColors.colorRed,
            label: 'Endereço de destino',
            address: ride.destination,
            small: small,
            value: value,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 14,
                color: AppColors.colorSecondary,
              ),
              const SizedBox(width: 6),
              Text('${_dateLabel(at)}  ·  ${_timeLabel(at)}', style: small),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                size: 15,
                color: AppColors.colorSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                'Valor pago: ${formatBRL(ride.price)}',
                style: GoogleFonts.montserrat(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.colorSecondary,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Icon(
                Icons.person,
                size: 18,
                color: AppColors.colorPrimary,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Motorista', style: small),
                  Text(driver.driverName, style: value),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _vehicleInfo('Tipo de veículo', driver.vehicleType,
                    small, value),
              ),
              Expanded(
                child: _vehicleInfo('Marca', driver.brand, small, value),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: _vehicleInfo('Cor', driver.color, small, value),
              ),
              Expanded(
                child: _vehicleInfo('Placa', driver.plate, small, value),
              ),
            ],
          ),
          const SizedBox(height: 16),
          WideButton(
            label: buttonLabel,
            icon: Icons.replay,
            color: AppColors.colorPrimary,
            centered: true,
            height: 44,
            fontSize: 14,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }

  Widget _addressRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String address,
    required TextStyle small,
    required TextStyle value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: small),
              Text(address, style: value),
            ],
          ),
        ),
      ],
    );
  }

  Widget _vehicleInfo(
    String label,
    String text,
    TextStyle small,
    TextStyle value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: small),
          Text(text, style: value),
        ],
      ),
    );
  }
}
