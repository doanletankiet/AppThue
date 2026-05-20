import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import '../../models/bike_model.dart';
import '../../models/station_model.dart';
import '../../services/firebase_service.dart';
import '../../theme/app_theme.dart';
import '../home/bike_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final UserModel currentUser;
  const HomeScreen({super.key, required this.currentUser});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _firebaseService = FirebaseService();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterStatus = 'Tất cả';
  List<StationModel> _stations = [];

  final List<String> _statusFilters = ['Tất cả', 'sẵn sàng', 'đang thuê', 'hỏng'];

  @override
  void initState() {
    super.initState();
    _loadStations();
  }

  Future<void> _loadStations() async {
    final stations = await _firebaseService.getStations();
    if (mounted) setState(() => _stations = stations);
  }

  String _stationName(String stationId) {
    return _stations.firstWhere(
      (s) => s.id == stationId,
      orElse: () => StationModel(id: '', name: 'Không xác định', address: '', lat: 0, lng: 0, phone: ''),
    ).name;
  }

  Color _statusColor(String status) {
    switch (status) {
      case BikeStatus.available: return Colors.green;
      case BikeStatus.renting: return Colors.orange;
      case BikeStatus.broken: return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _bikeIcon(String name) {
    if (name.toLowerCase().contains('điện') || name.toLowerCase().contains('e-bike')) {
      return Icons.electric_bike;
    }
    return Icons.pedal_bike;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Trạm xe VBGO',
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(CupertinoIcons.bell, color: AppTheme.primaryColor),
            onPressed: () {},
          )
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                        style: GoogleFonts.roboto(),
                        decoration: InputDecoration(
                          hintText: 'Tìm kiếm xe...',
                          prefixIcon: const Icon(CupertinoIcons.search),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Status filter chips
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _statusFilters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final f = _statusFilters[i];
                      final selected = _filterStatus == f;
                      return ChoiceChip(
                        label: Text(f, style: GoogleFonts.roboto(fontSize: 12)),
                        selected: selected,
                        onSelected: (_) => setState(() => _filterStatus = f),
                        selectedColor: AppTheme.primaryColor,
                        labelStyle: TextStyle(color: selected ? Colors.white : Colors.grey[800]),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Bikes List
          Expanded(
            child: StreamBuilder<List<BikeModel>>(
              stream: _firebaseService.bikesStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}'));
                }

                var bikes = snapshot.data ?? [];

                // Apply search filter
                if (_searchQuery.isNotEmpty) {
                  bikes = bikes.where((b) => b.name.toLowerCase().contains(_searchQuery)).toList();
                }

                // Apply status filter
                if (_filterStatus != 'Tất cả') {
                  bikes = bikes.where((b) => b.status == _filterStatus).toList();
                }

                if (bikes.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.pedal_bike_outlined, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text('Không có xe phù hợp',
                            style: GoogleFonts.roboto(color: Colors.grey[500], fontSize: 16)),
                      ],
                    ),
                  );
                }

                // Group by station
                final byStation = <String, List<BikeModel>>{};
                for (final bike in bikes) {
                  byStation.putIfAbsent(bike.stationId, () => []).add(bike);
                }

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: byStation.entries.map((entry) {
                    final stName = _stationName(entry.key);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Station header
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8, top: 8),
                          child: Row(
                            children: [
                              Icon(Icons.location_on, color: AppTheme.primaryColor, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(stName,
                                    style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.primaryColor)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text('${entry.value.length} xe',
                                    style: GoogleFonts.roboto(fontSize: 12, color: AppTheme.primaryColor)),
                              ),
                            ],
                          ),
                        ),
                        ...entry.value.map((bike) => _buildBikeCard(bike, stName)),
                        const SizedBox(height: 8),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBikeCard(BikeModel bike, String stationName) {
    final statusColor = _statusColor(bike.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Bike icon
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: bike.isAvailable
                    ? AppTheme.primaryColor.withOpacity(0.08)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_bikeIcon(bike.name), size: 38,
                  color: bike.isAvailable ? AppTheme.primaryColor : Colors.grey[400]),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(bike.name,
                      style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(bike.status,
                            style: GoogleFonts.roboto(fontSize: 11, color: statusColor, fontWeight: FontWeight.bold)),
                      ),
                      if (bike.isEsp32) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('ESP32 Live',
                              style: GoogleFonts.roboto(fontSize: 10, color: Colors.purple, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${(bike.pricePerHour / 1000).toStringAsFixed(0)}k đ/giờ',
                          style: GoogleFonts.roboto(color: AppTheme.secondaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(
                            builder: (_) => BikeDetailScreen(bike: bike, stationName: stationName, currentUser: widget.currentUser),
                          ));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: bike.isAvailable ? AppTheme.primaryColor : Colors.grey,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          minimumSize: Size.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text('Chi tiết', style: GoogleFonts.roboto(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
