/// Modelo de uma viagem disponível.
///
/// Ajuste os campos e o `fromJson` conforme o formato retornado pela sua API.
class Trip {
  const Trip({
    required this.id,
    required this.destination,
    required this.address,
    required this.date,
    required this.time,
  });

  final String id;
  final String destination; // Ex.: "Águas Claras"
  final String address; // Ex.: "DF - Q. 105"
  final DateTime date;
  final String time; // Ex.: "20:00"

  // TODO(API): adapte as chaves abaixo ao JSON real do backend.
  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'].toString(),
      destination: json['destination'] as String,
      address: json['address'] as String,
      date: DateTime.parse(json['date'] as String),
      time: json['time'] as String,
    );
  }
}