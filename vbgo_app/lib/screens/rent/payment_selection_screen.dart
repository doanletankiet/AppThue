import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/bike_model.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../services/firebase_service.dart';
import 'active_trip_screen.dart';

class PaymentSelectionScreen extends StatefulWidget {
  final BikeModel bike;
  final String stationName;
  final UserModel currentUser;

  const PaymentSelectionScreen({
    super.key,
    required this.bike,
    required this.stationName,
    required this.currentUser,
  });

  @override
  State<PaymentSelectionScreen> createState() => _PaymentSelectionScreenState();
}

class _PaymentSelectionScreenState extends State<PaymentSelectionScreen> {
  final _firebaseService = FirebaseService();
  String _selectedMethod = 'wallet';
  bool _isLoading = false;

  bool get _hasEnoughBalance =>
      widget.currentUser.balance >= widget.bike.pricePerHour;

  Future<void> _startRenting() async {
    if (_selectedMethod == 'wallet' && !_hasEnoughBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Số dư ví không đủ. Vui lòng nạp thêm.'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _firebaseService.startRenting(
        bikeId: widget.bike.id,
        userId: widget.currentUser.uid,
        isEsp32: widget.bike.isEsp32,
      );

      final startTime = DateTime.now().millisecondsSinceEpoch;

      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => ActiveTripScreen(
            bike: widget.bike,
            stationName: widget.stationName,
            currentUser: widget.currentUser,
            startTime: startTime,
            paymentMethod: _selectedMethod == 'wallet' ? 'Ví VBGO' : 'ZaloPay',
          ),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Xác nhận thuê xe',
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.primaryColor),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bike info
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.pedal_bike, size: 48, color: AppTheme.primaryColor),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.bike.name,
                                    style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 15)),
                                const SizedBox(height: 4),
                                Text(widget.stationName,
                                    style: GoogleFonts.roboto(color: Colors.grey[600], fontSize: 13)),
                                const SizedBox(height: 4),
                                Text('${(widget.bike.pricePerHour / 1000).toStringAsFixed(0)},000 đ/giờ',
                                    style: GoogleFonts.roboto(
                                        color: AppTheme.secondaryColor, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    Text('Chọn hình thức thanh toán',
                        style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // Wallet option
                    _paymentOption(
                      id: 'wallet',
                      title: 'Ví VBGO',
                      subtitle: 'Số dư: ${_formatMoney(widget.currentUser.balance)}',
                      icon: Icons.account_balance_wallet_outlined,
                      color: AppTheme.primaryColor,
                      badge: !_hasEnoughBalance ? 'Không đủ' : null,
                    ),
                    const SizedBox(height: 12),

                    // ZaloPay option
                    _paymentOption(
                      id: 'zalopay',
                      title: 'ZaloPay',
                      subtitle: widget.currentUser.paymentMethods['zalopay'] == true
                          ? 'Đã liên kết'
                          : 'Chưa liên kết (liên kết trong Hồ sơ)',
                      icon: Icons.payment,
                      color: Colors.blue[700]!,
                    ),
                  ],
                ),
              ),
            ),

            // Confirm Button
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _startRenting,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text('BẮT ĐẦU CHUYẾN ĐI',
                        style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentOption({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    String? badge,
  }) {
    final selected = _selectedMethod == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryColor.withOpacity(0.04) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primaryColor : Colors.grey[300]!,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(title, style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 15)),
                  if (badge != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(4)),
                      child: Text(badge, style: GoogleFonts.roboto(fontSize: 11, color: Colors.red[700])),
                    ),
                  ]
                ]),
                Text(subtitle, style: GoogleFonts.roboto(color: Colors.grey[600], fontSize: 13)),
              ]),
            ),
            if (selected)
              Icon(Icons.check_circle, color: AppTheme.primaryColor)
            else
              Icon(Icons.radio_button_unchecked, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  String _formatMoney(double amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)},${(amount % 1000).toInt().toString().padLeft(3, '0')} đ';
    }
    return '${amount.toInt()} đ';
  }
}
