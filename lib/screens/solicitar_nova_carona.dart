import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import '../components/button/wide_button.dart';
import '../components/inputs/input_search_where.dart';
import '../components/inputs/input_text.dart';
import '../components/notification.dart';
import '../core/calculos/calculo_carona.dart';
import '../data/repositories/ride_repository.dart';
import '../models/ride_models.dart';
import '../service/geocoding_service.dart';
import '../service/route_service.dart';
import '../theme/app_colors.dart';

/// Formulário aberto quando não há rotas compatíveis. Origem e destino já
/// vêm preenchidos da tela anterior, mas podem ser editados.
class SolicitarNovaCarona extends StatefulWidget {
  const SolicitarNovaCarona({
    super.key,
    required this.origin,
    required this.destination,
    this.passengers = 1,
  });

  final PlaceItem origin;
  final PlaceItem destination;
  final int passengers;

  @override
  State<SolicitarNovaCarona> createState() => _SolicitarNovaCaronaState();
}

class _SolicitarNovaCaronaState extends State<SolicitarNovaCarona> {
  final _formKey = GlobalKey<FormState>();
  final _rides = const RideRepository();

  late final TextEditingController _originController;
  late final TextEditingController _destinationController;
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  late final TextEditingController _passengersController;

  DateTime? _date;
  TimeOfDay? _time;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _originController = TextEditingController(text: widget.origin.name);
    _destinationController =
        TextEditingController(text: widget.destination.name);
    _passengersController =
        TextEditingController(text: '${widget.passengers}');
  }

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _passengersController.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null;

  String? _passengersValidator(String? v) {
    final required = _required(v);
    if (required != null) return required;
    final n = int.tryParse(v!.trim());
    if (n == null || n < 1 || n > 8) return 'Informe de 1 a 8 passageiros';
    return null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      _dateController.text =
          '${picked.day.toString().padLeft(2, '0')}/'
          '${picked.month.toString().padLeft(2, '0')}/'
          '${picked.year}';
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _time = picked;
      _timeController.text = picked.format(context);
    });
  }

  /// Usa as coordenadas conhecidas ou geocodifica o texto digitado.
  Future<LatLng?> _point(String text, PlaceItem fallback) async {
    if (text.trim() == fallback.name && fallback.latLng != null) {
      return fallback.latLng;
    }
    try {
      final found = await GeocodingService.search(text.trim());
      if (found.isNotEmpty) return found.first.latLng;
    } catch (_) {
      // Mantém as coordenadas anteriores, se houver.
    }
    return fallback.latLng;
  }

  /// Toda carona registrada passa pelo motor central de cálculo.
  Future<double> _calcularPreco(int passageiros) async {
    try {
      final from =
          await _point(_originController.text, widget.origin);
      final to =
          await _point(_destinationController.text, widget.destination);
      if (from == null || to == null) return 0;

      final distanciaKm = await RouteService.distanceKm(from, to);
      return calcularCaronaUniDrive(
        distanciaKm: distanciaKm,
        precoCombustivel: precoCombustivelPadraoUniDrive,
        consumoKmLitro: 10,
        ocupantes: passageiros,
      ).valorPorPessoa;
    } catch (_) {
      return 0;
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final origin = _originController.text.trim();
    final destination = _destinationController.text.trim();
    if (origin.isEmpty || destination.isEmpty) {
      _message('Informe a origem e o destino da carona.');
      return;
    }
    if (_date == null || _time == null) return;

    setState(() => _saving = true);
    try {
      final passageiros = int.parse(_passengersController.text.trim());
      final price = await _calcularPreco(passageiros);
      final departsAt = DateTime(
        _date!.year,
        _date!.month,
        _date!.day,
        _time!.hour,
        _time!.minute,
      );

      await _rides.createRequest(
        origin: origin,
        destination: destination,
        originLat: widget.origin.lat,
        originLng: widget.origin.lng,
        destinationLat: widget.destination.lat,
        destinationLng: widget.destination.lng,
        seats: passageiros,
        price: price,
        departsAt: departsAt,
      );
      if (!mounted) return;

      await NotificationDialog.show(
        context,
        icon: Icons.check_circle_outline,
        iconColor: AppColors.colorGreen,
        title: 'Solicitação registrada!',
        message: 'Sua solicitação de carona foi enviada.',
        actions: const [NotificationAction(label: 'OK')],
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) _message('Não foi possível registrar a solicitação.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Solicitar nova carona'),
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InputSearchWhere.tile(
                  icon: Icons.my_location,
                  hint: 'De onde?',
                  editable: true,
                  controller: _originController,
                ),
                const SizedBox(height: 16),
                InputSearchWhere.tile(
                  icon: Icons.location_on,
                  hint: 'Para onde?',
                  editable: true,
                  controller: _destinationController,
                ),
                const SizedBox(height: 16),
                InputText(
                  controller: _dateController,
                  hintText: 'Data',
                  readOnly: true,
                  onTap: _pickDate,
                  validator: _required,
                ),
                const SizedBox(height: 16),
                InputText(
                  controller: _timeController,
                  hintText: 'Hora',
                  readOnly: true,
                  onTap: _pickTime,
                  validator: _required,
                ),
                const SizedBox(height: 16),
                InputText(
                  controller: _passengersController,
                  hintText: 'Quantidade de passageiros',
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: _passengersValidator,
                ),
                const SizedBox(height: 24),
                WideButton(
                  label: _saving ? 'Registrando...' : 'Registrar',
                  color: AppColors.colorPrimary,
                  centered: true,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  onPressed: _saving ? null : _register,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
