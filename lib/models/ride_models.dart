import 'package:latlong2/latlong.dart';

import '../core/calculos/calculo_carona.dart';

/// Local (origem, destino ou rota disponível).
class PlaceItem {
  const PlaceItem({
    required this.name,
    required this.address,
    this.distance,
    this.lat,
    this.lng,
  });

  final String name; // Ex.: "UnDF"
  final String address; // Ex.: "1901 Thornridge Cir. Shiloh, Hawaii 81063"
  final String? distance; // Ex.: "1.1km"
  final double? lat; // latitude
  final double? lng; // longitude

  /// Coordenadas do local, se conhecidas.
  LatLng? get latLng => (lat != null && lng != null) ? LatLng(lat!, lng!) : null;

  // TODO(API): adicione um fromJson conforme o formato do seu backend.
}

/// Sugestão de preço calculada para a viagem.
class PriceSuggestion {
  const PriceSuggestion({
    required this.consumption,
    required this.fuelPrice,
    required this.price,
    this.vehicleImage,
  });

  final String consumption; // Ex.: "12"
  final String fuelPrice; // Ex.: "R$ 5,89"
  final double price; // Ex.: 60.0
  final String? vehicleImage; // URL (http...) ou asset

  // TODO(API): adicione um fromJson conforme o formato do seu backend.
}

/// Resultado confirmado na tela de sugestão de preço e devolvido ao formulário
/// de Oferecer Carona. Só existe depois de o motor ter calculado a viagem.
class SugestaoCaronaSelecionada {
  const SugestaoCaronaSelecionada({
    required this.resultado,
    required this.precoPorPassageiro,
    required this.ocupantes,
  });

  final ResultadoCalculoCarona resultado;
  final double precoPorPassageiro;
  final int ocupantes;
}

/// Dados públicos do motorista e do veículo de uma oferta, vindos da RPC
/// `get_driver_details` (que contorna a RLS restritiva de profiles/vehicles).
class DriverDetails {
  const DriverDetails({
    this.driverName = 'Motorista UniDrive',
    this.vehicleType = 'Carro',
    this.brand = 'Não informado',
    this.color = 'Não informado',
    this.year = 0,
    this.plate = 'Não informado',
  });

  final String driverName;
  final String vehicleType;
  final String brand;
  final String color;
  final int year;
  final String plate;

  String get yearLabel => year > 0 ? '$year' : 'Não informado';

  factory DriverDetails.fromJson(Map<String, dynamic> json) {
    return DriverDetails(
      driverName: (json['driverName'] as String?) ?? 'Motorista UniDrive',
      vehicleType: (json['vehicleType'] as String?) ?? 'Carro',
      brand: (json['brand'] as String?) ?? 'Não informado',
      color: (json['color'] as String?) ?? 'Não informado',
      year: (json['year'] as num?)?.toInt() ?? 0,
      plate: (json['plate'] as String?) ?? 'Não informado',
    );
  }
}

/// Dados da carona marcada (motorista, carro e valor).
class RideDetails {
  const RideDetails({
    required this.departureLabel,
    required this.driverName,
    required this.meetingPoint,
    required this.rating,
    required this.reviews,
    required this.price,
    this.driverPhoto,
    this.carImage,
  });

  final String departureLabel; // Ex.: "14h"
  final String driverName;
  final String meetingPoint; // Ex.: "Ponto de encontro: 800m (5min)"
  final double rating;
  final int reviews;
  final String price; // Ex.: "R$36,00"
  final String? driverPhoto; // URL (http...) ou asset
  final String? carImage; // URL (http...) ou asset

  // TODO(API): adicione um fromJson conforme o formato do seu backend.
}

/// Formata um valor em reais. Ex.: 60.0 -> "R$ 60,00".
String formatBRL(double value) =>
    'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';