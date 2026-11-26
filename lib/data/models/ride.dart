/// Linha da tabela `public.rides`.
///
/// `kind = request` é uma solicitação de carona (fluxo passageiro);
/// `kind = offer` é uma carona oferecida (fluxo motorista).
class Ride {
  const Ride({
    this.id,
    required this.userId,
    this.kind = 'request',
    required this.origin,
    required this.destination,
    this.originLat,
    this.originLng,
    this.destinationLat,
    this.destinationLng,
    this.seats = 1,
    this.price = 0,
    this.status = 'open',
    this.departsAt,
    this.driverId,
    this.createdAt,
  });

  final String? id;
  final String userId;
  final String kind;
  final String origin;
  final String destination;
  final double? originLat;
  final double? originLng;
  final double? destinationLat;
  final double? destinationLng;
  final int seats;
  final double price;
  final String status;
  final DateTime? departsAt;
  final String? driverId;
  final DateTime? createdAt;

  bool get isOpen => status == 'open';

  factory Ride.fromMap(Map<String, dynamic> map) {
    return Ride(
      id: map['id'] as String?,
      userId: map['user_id'] as String,
      kind: (map['kind'] as String?) ?? 'request',
      origin: map['origin'] as String,
      destination: map['destination'] as String,
      originLat: (map['origin_lat'] as num?)?.toDouble(),
      originLng: (map['origin_lng'] as num?)?.toDouble(),
      destinationLat: (map['destination_lat'] as num?)?.toDouble(),
      destinationLng: (map['destination_lng'] as num?)?.toDouble(),
      seats: (map['seats'] as num?)?.toInt() ?? 1,
      price: ((map['price_cents'] as num?) ?? 0) / 100.0,
      status: (map['status'] as String?) ?? 'open',
      departsAt: map['departs_at'] == null
          ? null
          : DateTime.tryParse(map['departs_at'] as String),
      driverId: map['driver_id'] as String?,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.tryParse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'kind': kind,
        'origin': origin,
        'destination': destination,
        'origin_lat': originLat,
        'origin_lng': originLng,
        'destination_lat': destinationLat,
        'destination_lng': destinationLng,
        'seats': seats,
        'price_cents': (price * 100).round(),
        'status': status,
        'departs_at': departsAt?.toIso8601String(),
        'driver_id': driverId,
      };
}
