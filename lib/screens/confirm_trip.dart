// import 'package:flutter/material.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:latlong2/latlong.dart';

// import '../components/notification.dart';
// import '../components/app_overlay.dart';
// import '../components/button/wide_button.dart';
// import '../components/map_overlay.dart';
// import '../data/repositories/ride_repository.dart';
// import '../models/ride_models.dart';
// import '../service/route_service.dart';
// import '../theme/app_colors.dart';
// import 'ride_details.dart';

// /// Tela 3 do fluxo: confirmar partida. Mostra origem, destino e a rota no
// /// mapa. Ao confirmar, exibe a notificação no meio da tela e segue para os
// /// detalhes da carona.
// class ConfirmTrip extends StatefulWidget {
//   const ConfirmTrip({
//     super.key,
//     required this.origin,
//     required this.destination,
//     required this.passengers,
//     required this.price,
//   });

//   final PlaceItem origin;
//   final PlaceItem destination;
//   final int passengers;
//   final double price;

//   @override
//   State<ConfirmTrip> createState() => _ConfirmTripState();
// }

// class _ConfirmTripState extends State<ConfirmTrip> {
//   final RideRepository _rides = const RideRepository();
//   bool _confirming = false;
//   List<LatLng> _route = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadRoute();
//   }

//   /// Calcula a rota entre origem e destino (precisa das coordenadas).
//   Future<void> _loadRoute() async {
//     final from = widget.origin.latLng;
//     final to = widget.destination.latLng;
//     if (from == null || to == null) return;

//     try {
//       final points = await RouteService.route(from, to);
//       if (!mounted) return;
//       setState(() => _route = points);
//     } catch (_) {
//       // Sem rota: o mapa mostra só os marcadores.
//     }
//   }

//   Future<void> _confirm() async {
//     setState(() => _confirming = true);
//     try {
//       final rideId = await _rides.createRequest(
//         origin: widget.origin.name,
//         destination: widget.destination.name,
//         originLat: widget.origin.lat,
//         originLng: widget.origin.lng,
//         destinationLat: widget.destination.lat,
//         destinationLng: widget.destination.lng,
//         seats: widget.passengers,
//         price: widget.price,
//       );
//       if (!mounted) return;

//       await NotificationDialog.show(
//         context,
//         icon: Icons.check,
//         iconColor: AppColors.colorGreen,
//         title: 'Partida confirmada!',
//         message: 'Sua carona foi confirmada. Acompanhe os detalhes a seguir.',
//         actions: const [NotificationAction(label: 'Ver carona')],
//       );
//       if (!mounted) return;

//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(
//           builder: (_) => RideDetailsScreen(rideId: rideId),
//         ),
//       );
//     } catch (_) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Não foi possível confirmar a partida.')),
//       );
//     } finally {
//       if (mounted) setState(() => _confirming = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final from = widget.origin.latLng;
//     final to = widget.destination.latLng;

//     return MapOverlay(
//       // Enquadra a rota (ou origem e destino, enquanto a rota carrega).
//       fitPoints: _route.length >= 2
//           ? _route
//           : [?from, ?to],
//       center: from ?? to,
//       markers: [
//         if (from != null) MapMarkers.pin(from, color: AppColors.colorPrimary),
//         if (to != null) MapMarkers.pin(to, color: AppColors.colorPrimary),
//       ],
//       polylines: [
//         if (_route.length >= 2)
//           Polyline(
//             points: _route,
//             strokeWidth: 5,
//             color: AppColors.text,
//           ),
//       ],
//       overlay: AppOverlay(
//         title: 'Confirmar Carona',
//         titleWeight: FontWeight.w500,
//         contentPadding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
//         buttons: [
//           WideButton(
//             label: _confirming ? 'Confirmando...' : 'Confirmar Partida',
//             color: AppColors.colorGreen,
//             centered: true,
//             fontSize: 18,
//             onPressed: _confirming ? null : _confirm,
//           ),
//         ],
//         child: Column(
//           children: [
//             _StopRow(
//               name: widget.origin.name,
//               address: widget.origin.address,
//             ),
//             const _DottedConnector(),
//             _StopRow(
//               name: widget.destination.name,
//               address: widget.destination.address,
//               trailing: widget.destination.distance,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _StopRow extends StatelessWidget {
//   const _StopRow({required this.name, required this.address, this.trailing});

//   final String name;
//   final String address;
//   final String? trailing;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Icon(Icons.location_on, size: 24, color: Color(0xFF3A3A3C)),
//         const SizedBox(width: 10),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 name,
//                 style: GoogleFonts.montserrat(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w500,
//                   color: const Color(0xFF3A3A3C),
//                 ),
//               ),
//               Text(
//                 address,
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//                 style: GoogleFonts.montserrat(
//                   fontSize: 11,
//                   color: AppColors.subtitle,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         if (trailing != null)
//           Text(
//             trailing!,
//             style: GoogleFonts.montserrat(
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//               color: AppColors.text,
//             ),
//           ),
//       ],
//     );
//   }
// }

// /// Linha pontilhada vertical que liga origem e destino.
// class _DottedConnector extends StatelessWidget {
//   const _DottedConnector();

//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: Alignment.centerLeft,
//       child: Padding(
//         padding: const EdgeInsets.only(left: 11),
//         child: Column(
//           children: List.generate(
//             4,
//             (_) => Container(
//               width: 1.5,
//               height: 3,
//               margin: const EdgeInsets.symmetric(vertical: 1.5),
//               color: AppColors.subtitle,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }