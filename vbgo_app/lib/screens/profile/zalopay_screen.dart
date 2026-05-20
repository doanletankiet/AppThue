import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

class ZaloPayScreen extends StatefulWidget {
  final UserModel currentUser;
  const ZaloPayScreen({super.key, required this.currentUser});

  @override
  State<ZaloPayScreen> createState() => _ZaloPayScreenState();
}

class _ZaloPayScreenState extends State<ZaloPayScreen> {
  final _authService = AuthService();
  bool _isLinked = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isLinked = widget.currentUser.paymentMethods['zalopay'] == true;
  }

  Future<void> _linkZaloPay() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1)); // Mock ZaloPay OAuth
    await _authService.addZaloPay();
    setState(() {
      _isLinked = true;
      _isLoading = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Đã liên kết ZaloPay thành công!'), backgroundColor: Colors.green));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Liên kết ZaloPay',
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.primaryColor),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.payment, size: 56, color: Colors.blue[700]),
              ),
              const SizedBox(height: 24),
              Text('ZaloPay', style: GoogleFonts.roboto(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                _isLinked
                    ? 'ZaloPay đã được liên kết với tài khoản của bạn. Bạn có thể sử dụng ZaloPay để thanh toán khi thuê xe.'
                    : 'Liên kết ZaloPay để thanh toán nhanh chóng, an toàn khi thuê xe đạp VBGO.',
                style: GoogleFonts.roboto(fontSize: 15, color: Colors.grey[700], height: 1.6),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              if (_isLinked)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green[700]),
                      const SizedBox(width: 12),
                      Text('Đã liên kết ZaloPay',
                          style: GoogleFonts.roboto(color: Colors.green[700], fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                )
              else
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _linkZaloPay,
                  icon: const Icon(Icons.link),
                  label: _isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text('LIÊN KẾT ZALOPAY', style: GoogleFonts.roboto(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
