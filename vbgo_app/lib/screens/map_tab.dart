import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/firebase_service.dart';
import '../models/bike_model.dart';
import '../models/station_model.dart';
import '../theme/app_theme.dart';

class MapTab extends StatefulWidget {
  const MapTab({super.key});

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  final FirebaseService _firebaseService = FirebaseService();
  final MapController _mapController = MapController();
  List<StationModel> _stations = [];

  // ĐHQG as default center
  static const LatLng _defaultCenter = LatLng(10.870094, 106.803087);

  @override
  void initState() {
    super.initState();
    _loadStations();
  }

  Future<void> _loadStations() async {
    final stations = await _firebaseService.getStations();
    if (mounted) setState(() => _stations = stations);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bản đồ trạm xe',
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<Map<String, double>>(
        stream: _firebaseService.locationStream,
        builder: (context, locationSnap) {
          final esp32Lat = locationSnap.data?['lat'] ?? _defaultCenter.latitude;
          final esp32Lng = locationSnap.data?['lng'] ?? _defaultCenter.longitude;
          final esp32Location = LatLng(esp32Lat, esp32Lng);

          return StreamBuilder<List<BikeModel>>(
            stream: _firebaseService.bikesStream,
            builder: (context, bikesSnap) {
              final bikes = bikesSnap.data ?? [];

              return FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: esp32Location,
                  initialZoom: 15.5,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.sojou.vbgo_app',
                  ),

                  // Station markers
                  MarkerLayer(
                    markers: _stations.map((station) {
                      return Marker(
                        point: LatLng(station.lat, station.lng),
                        width: 180,
                        height: 70,
                        child: _StationMarker(station: station),
                      );
                    }).toList(),
                  ),

                  // Bike markers from Firebase
                  MarkerLayer(
                    markers: bikes.map((bike) {
                      // Use ESP32 live location for the hardware bike, else use stored location
                      final lat = bike.isEsp32 ? esp32Lat : bike.lat;
                      final lng = bike.isEsp32 ? esp32Lng : bike.lng;
                      return Marker(
                        point: LatLng(lat, lng),
                        width: 60,
                        height: 60,
                        child: _BikeMarker(bike: bike),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            heroTag: 'center_map',
            backgroundColor: Colors.white,
            onPressed: () {
              _mapController.move(_defaultCenter, 15.5);
            },
            child: Icon(Icons.my_location, color: AppTheme.primaryColor),
          ),
          const SizedBox(height: 12),
          // Legend
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _legendItem(Colors.green, 'Sẵn sàng'),
                const SizedBox(height: 4),
                _legendItem(Colors.orange, 'Đang thuê'),
                const SizedBox(height: 4),
                _legendItem(Colors.red, 'Hỏng'),
                const SizedBox(height: 4),
                _legendItem(AppTheme.primaryColor, 'Trạm xe'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.roboto(fontSize: 11)),
      ],
    );
  }
}

class _StationMarker extends StatelessWidget {
  final StationModel station;
  const _StationMarker({required this.station});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4)],
          ),
          child: Text(
            station.name.split(' ').take(3).join(' '),
            style: GoogleFonts.roboto(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ),
        const Icon(Icons.location_on, color: AppTheme.primaryColor, size: 28),
      ],
    );
  }
}

class _BikeMarker extends StatelessWidget {
  final BikeModel bike;
  const _BikeMarker({required this.bike});

  Color get _color {
    switch (bike.status) {
      case BikeStatus.available: return Colors.green;
      case BikeStatus.renting: return Colors.orange;
      case BikeStatus.broken: return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(color: _color, width: 2),
      ),
      child: Icon(
        bike.name.toLowerCase().contains('điện') ? Icons.electric_bike : Icons.pedal_bike,
        color: _color,
        size: 24,
      ),
    );
  }
}
