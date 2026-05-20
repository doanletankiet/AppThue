import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/bike_model.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../services/firebase_service.dart';
import '../../main_screen.dart';

class ActiveTripScreen extends StatefulWidget {
  final BikeModel bike;
  final String stationName;
  final UserModel currentUser;
  final int startTime;
  final String paymentMethod;

  const ActiveTripScreen({
    super.key,
    required this.bike,
    required this.stationName,
    required this.currentUser,
    required this.startTime,
    required this.paymentMethod,
  });

  @override
  State<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends State<ActiveTripScreen> {
  final _firebaseService = FirebaseService();
  late Timer _timer;
  Duration _elapsed = Duration.zero;
  bool _isEnding = false;

  double get _currentCost {
    final hours = _elapsed.inSeconds / 3600.0;
    final cost = hours * widget.bike.pricePerHour;
    return cost < (widget.bike.pricePerHour / 60) ? (widget.bike.pricePerHour / 60) : cost;
  }

  @override
  void initState() {
    super.initState();
    // Calculate elapsed time in case screen was rebuilt
    final alreadyElapsed = DateTime.now().millisecondsSinceEpoch - widget.startTime;
    _elapsed = Duration(milliseconds: alreadyElapsed);

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final h = _elapsed.inHours;
    final m = _elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  Future<void> _endTrip() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Xác nhận trả xe', style: GoogleFonts.roboto(fontWeight: FontWeight.bold)),
        content: Text(
          'Bạn muốn kết thúc chuyến đi?\nChi phí dự kiến: ${_formatMoney(_currentCost)}',
          style: GoogleFonts.roboto(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Tiếp tục đi', style: GoogleFonts.roboto(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600]),
            child: Text('Trả xe', style: GoogleFonts.roboto()),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isEnding = true);
    _timer.cancel();

    try {
      final finalCost = await _firebaseService.endRenting(
        bikeId: widget.bike.id,
        userId: widget.currentUser.uid,
        startTime: widget.startTime,
        pricePerHour: widget.bike.pricePerHour,
        bikeName: widget.bike.name,
        stationName: widget.stationName,
        paymentMethod: widget.paymentMethod,
        isEsp32: widget.bike.isEsp32,
      );

      if (!mounted) return;

      // Show receipt
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Column(children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 56),
            const SizedBox(height: 12),
            Text('Trả xe thành công!', style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          ]),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            const Divider(),
            _receiptRow('Xe', widget.bike.name),
            const SizedBox(height: 8),
            _receiptRow('Thời gian', _formattedTime),
            const SizedBox(height: 8),
            _receiptRow('Thanh toán', widget.paymentMethod),
            const Divider(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Tổng cộng', style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(_formatMoney(finalCost),
                  style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.secondaryColor, fontSize: 18)),
            ]),
          ]),
          actions: [
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => MainScreen(currentUser: widget.currentUser)),
                  (route) => false,
                ),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                child: Text('Về trang chủ', style: GoogleFonts.roboto()),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
        setState(() => _isEnding = false);
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
        });
      }
    }
  }

  Widget _receiptRow(String label, String value) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: GoogleFonts.roboto(color: Colors.grey[600])),
      Text(value, style: GoogleFonts.roboto(fontWeight: FontWeight.w500)),
    ]);
  }

  String _formatMoney(double amount) {
    final rounded = amount.round();
    if (rounded >= 1000) {
      return '${(rounded ~/ 1000)},${(rounded % 1000).toString().padLeft(3, '0')} đ';
    }
    return '$rounded đ';
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text('Đang thuê xe',
              style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Fall warning
              StreamBuilder<String>(
                stream: _firebaseService.vehicleConditionStream,
                builder: (_, snap) {
                  if (snap.data == 'Xe ngã') {
                    return Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(12)),
                      child: Row(children: [
                        const Icon(Icons.warning_amber_rounded, color: Colors.white),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('CẢNH BÁO: Xe của bạn có thể đã bị ngã!',
                              style: GoogleFonts.roboto(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ]),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              const Spacer(),

              // Timer widget
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: AppTheme.primaryColor.withOpacity(0.15), blurRadius: 30, spreadRadius: 10),
                  ],
                  border: Border.all(color: AppTheme.primaryColor.withOpacity(0.25), width: 8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.pedal_bike, size: 36, color: AppTheme.primaryColor),
                    const SizedBox(height: 8),
                    Text(_formattedTime,
                        style: GoogleFonts.roboto(
                            fontSize: 40, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                    Text('đang chạy', style: GoogleFonts.roboto(fontSize: 12, color: Colors.grey[500])),
                  ],
                ),
              ),

              const SizedBox(height: 28),
              Text(widget.bike.name,
                  style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text('Chi phí hiện tại: ${_formatMoney(_currentCost)}',
                  style: GoogleFonts.roboto(fontSize: 16, color: AppTheme.secondaryColor, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('Phương thức: ${widget.paymentMethod}',
                  style: GoogleFonts.roboto(fontSize: 13, color: Colors.grey[600])),

              const Spacer(),

              // End trip button
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: ElevatedButton(
                  onPressed: _isEnding ? null : _endTrip,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                  ),
                  child: _isEnding
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(CupertinoIcons.lock_fill, size: 22),
                          const SizedBox(width: 10),
                          Text('TRẢ XE (KHÓA XE)',
                              style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                        ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
