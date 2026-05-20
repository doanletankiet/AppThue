import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import 'rent/payment_selection_screen.dart';
import '../services/firebase_service.dart';
import '../models/bike_model.dart';

class QRTab extends StatefulWidget {
  final UserModel currentUser;
  const QRTab({super.key, required this.currentUser});

  @override
  State<QRTab> createState() => _QRTabState();
}

class _QRTabState extends State<QRTab> {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isScanned = false;

  void _onDetect(BarcodeCapture capture) {
    if (_isScanned) return;
    final barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      final rawValue = barcode.rawValue ?? 'BIKE_S1_01';
      setState(() => _isScanned = true);
      _handleScan(rawValue);
      break;
    }
  }

  void _handleScan(String bikeId) async {
    // Try to look up the bike from Firebase
    final bikes = await _firebaseService.bikesStream.first;
    final bike = bikes.firstWhere(
      (b) => b.id == bikeId,
      orElse: () => BikeModel(
        id: bikeId,
        name: 'Xe đạp VBGO',
        stationId: 'station_01',
        status: BikeStatus.available,
        pricePerHour: 5000,
        lat: 10.870094,
        lng: 106.803087,
      ),
    );

    if (!mounted) return;

    if (!bike.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Xe "${bike.name}" hiện ${bike.status}'),
          backgroundColor: Colors.orange,
        ),
      );
      setState(() => _isScanned = false);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentSelectionScreen(
          bike: bike,
          stationName: 'Trạm ĐHQG TP.HCM',
          currentUser: widget.currentUser,
        ),
      ),
    ).then((_) => setState(() => _isScanned = false));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quét mã QR để thuê xe',
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.primaryColor),
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          MobileScanner(onDetect: _onDetect),

          // QR Overlay
          Container(
            decoration: ShapeDecoration(
              shape: QrScannerOverlayShape(
                borderColor: AppTheme.secondaryColor,
                borderRadius: 12,
                borderLength: 32,
                borderWidth: 10,
                cutOutSize: 260,
              ),
            ),
          ),

          // Bottom instructions
          Positioned(
            bottom: 60,
            child: Column(
              children: [
                Text(
                  'Căn chỉnh mã QR trên xe vào khung',
                  style: GoogleFonts.roboto(color: Colors.white, fontSize: 15),
                ),
                const SizedBox(height: 20),
                // Test button for demo (no real QR scanner hardware needed)
                ElevatedButton.icon(
                  onPressed: () => _handleScan('BIKE_S1_01'),
                  icon: const Icon(Icons.play_arrow),
                  label: Text('Mô phỏng quét (BIKE_S1_01)', style: GoogleFonts.roboto()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.secondaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// QR Scanner overlay shape
class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final double overlayAlpha;
  final double borderRadius;
  final double borderLength;
  final double cutOutSize;

  const QrScannerOverlayShape({
    this.borderColor = Colors.red,
    this.borderWidth = 3.0,
    this.overlayAlpha = 150,
    this.borderRadius = 0,
    this.borderLength = 40,
    this.cutOutSize = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(10);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..fillType = PathFillType.evenOdd..addPath(getOuterPath(rect), Offset.zero);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..moveTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final width = rect.width;
    final height = rect.height;
    final borderOffset = borderWidth / 2;
    final cutOutRect = Rect.fromLTWH(
      rect.left + width / 2 - cutOutSize / 2 + borderOffset,
      rect.top + height / 2 - cutOutSize / 2 + borderOffset,
      cutOutSize - borderOffset * 2,
      cutOutSize - borderOffset * 2,
    );

    final bg = Paint()..color = Colors.black.withAlpha(overlayAlpha.toInt())..style = PaintingStyle.fill;
    final border = Paint()..color = borderColor..style = PaintingStyle.stroke..strokeWidth = borderWidth;
    final clear = Paint()..color = borderColor..style = PaintingStyle.fill..blendMode = BlendMode.dstOut;

    canvas
      ..saveLayer(rect, bg)
      ..drawRect(rect, bg)
      ..drawRRect(RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)), clear)
      ..restore();
    canvas.drawRRect(RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)), border);
  }

  @override
  ShapeBorder scale(double t) => QrScannerOverlayShape(borderColor: borderColor, borderWidth: borderWidth);
}
