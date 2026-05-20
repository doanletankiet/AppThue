import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/bike_model.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../rent/payment_selection_screen.dart';

class BikeDetailScreen extends StatelessWidget {
  final BikeModel bike;
  final String stationName;
  final UserModel currentUser;

  const BikeDetailScreen({
    super.key,
    required this.bike,
    required this.stationName,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = bike.isAvailable ? Colors.green : (bike.isBroken ? Colors.red : Colors.orange);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Chi tiết xe',
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.primaryColor),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Bike Image
              Center(
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    color: bike.isAvailable
                        ? AppTheme.primaryColor.withOpacity(0.05)
                        : Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    bike.name.toLowerCase().contains('điện') ? Icons.electric_bike : Icons.pedal_bike,
                    size: 100,
                    color: bike.isAvailable ? AppTheme.primaryColor : Colors.grey[400],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Name
              Text(bike.name,
                  style: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),

              // Status + Price Row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(bike.status,
                        style: GoogleFonts.roboto(
                            fontSize: 14, color: statusColor, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('${(bike.pricePerHour / 1000).toStringAsFixed(0)}k đ/giờ',
                        style: GoogleFonts.roboto(
                            fontSize: 14, color: AppTheme.secondaryColor, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Detail Card
              _infoCard(children: [
                Text('Thông tin chi tiết',
                    style: GoogleFonts.roboto(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                const Divider(height: 28),
                _row(Icons.tag, 'Mã xe', bike.id),
                const SizedBox(height: 14),
                _row(Icons.location_on_outlined, 'Trạm', stationName),
                const SizedBox(height: 14),
                _row(Icons.attach_money, 'Giá thuê', '${(bike.pricePerHour / 1000).toStringAsFixed(0)},000 đ/giờ'),
                if (bike.isEsp32) ...[
                  const SizedBox(height: 14),
                  _row(Icons.router, 'Loại', 'Xe kết nối ESP32 (GPS Live)'),
                ],
              ]),
              const SizedBox(height: 24),

              // Contact Card
              _infoCard(children: [
                Text('Thông tin liên hệ',
                    style: GoogleFonts.roboto(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                const Divider(height: 28),
                _row(Icons.phone_outlined, 'Hotline hỗ trợ', '1900 8080'),
                const SizedBox(height: 14),
                _row(Icons.access_time, 'Giờ mở cửa', '6:00 - 22:00'),
              ]),
              const SizedBox(height: 36),

              // Rent Button
              ElevatedButton(
                onPressed: bike.isAvailable
                    ? () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => PaymentSelectionScreen(
                            bike: bike,
                            stationName: stationName,
                            currentUser: currentUser,
                          ),
                        ));
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  disabledBackgroundColor: Colors.grey[300],
                ),
                child: Text(
                  bike.isAvailable ? 'THUÊ XE NGAY' : bike.isBroken ? 'XE ĐANG BẢO TRÌ' : 'XE ĐANG ĐƯỢC THUÊ',
                  style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _row(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey[600], size: 20),
        const SizedBox(width: 12),
        Text(title, style: GoogleFonts.roboto(color: Colors.grey[700], fontSize: 15)),
        const Spacer(),
        Flexible(
          child: Text(value,
              style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 15),
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
