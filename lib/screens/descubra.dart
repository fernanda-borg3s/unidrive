import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/trip_details.dart'; // Trip e TripCard
import '../data/models/ride.dart';
import '../data/repositories/ride_repository.dart';
import '../theme/app_colors.dart';
import 'ride_details.dart';

/// Critérios de ordenação disponíveis no filtro da tela Descubra.
enum _SortOption {
  tituloAz('Título (A–Z)'),
  menorPreco('Menor preço'),
  dataProxima('Data mais próxima'),
  dataLonginqua('Data mais distante');

  const _SortOption(this.label);
  final String label;
}

/// Tela "Descubra": todas as ofertas de carona disponíveis no banco.
class Descubra extends StatefulWidget {
  const Descubra({super.key});

  @override
  State<Descubra> createState() => _DescubraState();
}

class _DescubraState extends State<Descubra> {
  final RideRepository _rides = const RideRepository();

  List<Ride> _ridesDisponiveis = [];
  bool _loading = true;
  String? _error;

  _SortOption? _sortOption;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final rides = await _rides.listAvailable();
      if (!mounted) return;
      setState(() => _ridesDisponiveis = rides);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Não foi possível carregar as rotas.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Aplica data selecionada e ordenação à lista vinda do banco.
  List<Ride> get _filteredRides {
    var rides = List<Ride>.from(_ridesDisponiveis);

    final date = _selectedDate;
    if (date != null) {
      rides = rides.where((r) {
        final at = r.departsAt ?? r.createdAt;
        return at != null &&
            at.year == date.year &&
            at.month == date.month &&
            at.day == date.day;
      }).toList();
    }

    switch (_sortOption) {
      case _SortOption.tituloAz:
        rides.sort((a, b) =>
            a.destination.toLowerCase().compareTo(b.destination.toLowerCase()));
        break;
      case _SortOption.menorPreco:
        rides.sort((a, b) => a.price.compareTo(b.price));
        break;
      case _SortOption.dataProxima:
        rides.sort((a, b) => _dateOf(a).compareTo(_dateOf(b)));
        break;
      case _SortOption.dataLonginqua:
        rides.sort((a, b) => _dateOf(b).compareTo(_dateOf(a)));
        break;
      case null:
        break;
    }

    return rides;
  }

  DateTime _dateOf(Ride ride) => ride.departsAt ?? ride.createdAt ?? DateTime(2100);

  bool get _hasFilters => _sortOption != null || _selectedDate != null;

  /// Abre o painel de filtros e atualiza a lista ao fechar.
  Future<void> _openFilter() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Filtrar Caronas',
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.colorSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RadioGroup<_SortOption>(
                    groupValue: _sortOption,
                    onChanged: (value) =>
                        setSheetState(() => _sortOption = value),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final option in _SortOption.values)
                          RadioListTile<_SortOption>(
                            title: Text(option.label),
                            value: option,
                            activeColor: AppColors.colorPrimary,
                          ),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.calendar_month,
                        color: AppColors.colorPrimary),
                    title: const Text('Selecionar data'),
                    subtitle: Text(_selectedDate == null
                        ? 'Nenhuma'
                        : _formatDate(_selectedDate!)),
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate ?? now,
                        firstDate: DateTime(now.year - 1),
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setSheetState(() => _selectedDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setSheetState(() {
                            _sortOption = null;
                            _selectedDate = null;
                          }),
                          child: const Text('Limpar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.colorPrimary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text('Aplicar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (mounted) setState(() {});
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  /// Abre os detalhes da oferta para o passageiro solicitar a carona.
  void _onCheckTrip(Ride ride) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RideDetailsScreen(
          ride: ride,
          mode: RideDetailsMode.offer,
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
          'Descubra',
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtrar Caronas',
            color: _hasFilters ? AppColors.colorPrimary : AppColors.subtitle,
            onPressed: _openFilter,
          ),
        ],
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Caronas Disponíveis',
              style: GoogleFonts.montserrat(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.colorSecondary,
              ),
            ),
          ),
        ),
        Expanded(child: _buildList()),
      ],
    );
  }

  Widget _buildList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              style: GoogleFonts.montserrat(color: AppColors.subtitle),
            ),
            TextButton(
              onPressed: _loadTrips,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    final rides = _filteredRides;
    if (rides.isEmpty) {
      return Center(
        child: Text(
          _hasFilters
              ? 'Nenhuma carona encontrada com esses filtros.'
              : 'Nenhuma carona disponível.',
          style: GoogleFonts.montserrat(color: AppColors.subtitle),
          textAlign: TextAlign.center,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTrips,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
        itemCount: rides.length,
        itemBuilder: (context, index) {
          final ride = rides[index];
          return TripCard(
            trip: Trip.fromRide(ride),
            buttonLabel: 'Pegar carona',
            onCheck: () => _onCheckTrip(ride),
          );
        },
      ),
    );
  }
}
