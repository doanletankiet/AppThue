import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/trip_model.dart';
import '../../theme/app_theme.dart';

class HistoryDetailScreen extends StatelessWidget {
  final TripModel trip;
  const HistoryDetailScreen({super.key, required this.trip});

  String _formatDateTime(int? ts) {
    if (ts == null) return '--';
    final dt = DateTime.fromMillisecondsSinceEpoch(ts);
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _formatMoney(double amount) {
    final rounded = amount.round();
    if (rounded >= 1000) {
      return '${(rounded ~/ 1000)},${(rounded % 1000).toString().padLeft(3, '0')} đ';
    }
    return '$rounded đ';
  }

  String _formatDuration(int minutes) {
    if (minutes < 60) return '$minutes phút';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m > 0 ? '$h giờ $m phút' : '$h giờ';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Chi tiết chuyến đi',
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.primaryColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.green[50], shape: BoxShape.circle),
                    child: Icon(Icons.check_circle, color: Colors.green[700], size: 48),
                  ),
                  const SizedBox(height: 16),
                  Text('Chuyến đi hoàn thành',
                      style: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green[700])),
                  const SizedBox(height: 4),
                  Text('#${trip.id.substring(0, 8).toUpperCase()}',
                      style: GoogleFonts.roboto(color: Colors.grey[500])),
                ],
              ),
            ),
            const SizedBox(height: 36),

            // Trip info
            _card('Thông tin chuyến đi', [
              _row('Phương tiện', trip.bikeName),
              _row('Trạm xe', trip.stationName),
              _row('Thời điểm bắt đầu', _formatDateTime(trip.startTime)),
              _row('Thời điểm kết thúc', _formatDateTime(trip.endTime)),
              _row('Thời gian thuê', _formatDuration(trip.durationMinutes)),
            ]),
            const SizedBox(height: 20),

            // Payment info
            _card('Thông tin thanh toán', [
              _row('Phương thức', trip.paymentMethod),
              _row('Đơn giá', '5,000 đ/giờ'),
              const Divider(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Tổng thanh toán', style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(_formatMoney(trip.cost),
                    style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.secondaryColor, fontSize: 20)),
              ]),
            ]),
            const SizedBox(height: 32),

            // Report button
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.support_agent),
              label: Text('Báo cáo sự cố', style: GoogleFonts.roboto()),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red[700],
                side: BorderSide(color: Colors.red[200]!),
                padding: const EdgeInsets.symmetric(vertical: 14),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.roboto(fontSize: 17, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          const Divider(height: 28),
          ...children,
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 2, child: Text(label, style: GoogleFonts.roboto(color: Colors.grey[600], fontSize: 14))),
        Expanded(flex: 3, child: Text(value,
            style: GoogleFonts.roboto(fontWeight: FontWeight.w500, fontSize: 14), textAlign: TextAlign.right)),
      ]),
    );
  }
}
