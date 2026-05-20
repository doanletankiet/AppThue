import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';
import 'history_screen.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import 'zalopay_screen.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel currentUser;
  const ProfileScreen({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final firebaseService = FirebaseService();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Tài khoản',
            style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<UserModel?>(
        stream: authService.userStream,
        builder: (context, snapshot) {
          final user = snapshot.data ?? currentUser;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // User Header Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(CupertinoIcons.person_solid, size: 34, color: Colors.white),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user.name.isEmpty ? 'Người dùng VBGO' : user.name,
                                    style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 2),
                                Text(user.phone, style: GoogleFonts.roboto(color: Colors.grey[600], fontSize: 14)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.edit_outlined, color: AppTheme.primaryColor),
                            onPressed: () => Navigator.push(context,
                                MaterialPageRoute(builder: (_) => EditProfileScreen(currentUser: user))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Wallet Balance
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.primaryColor, AppTheme.primaryColor.withOpacity(0.8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.account_balance_wallet, color: Colors.white, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Số dư ví VBGO',
                                      style: GoogleFonts.roboto(color: Colors.white70, fontSize: 13)),
                                  Text(_formatMoney(user.balance),
                                      style: GoogleFonts.roboto(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => _showTopUp(context, user.uid, firebaseService),
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.2),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: Text('Nạp tiền', style: GoogleFonts.roboto(fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Settings List
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      _menuTile(context, CupertinoIcons.person, 'Thông tin cá nhân', () =>
                          Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen(currentUser: user)))),
                      const Divider(height: 1),
                      _menuTile(context, CupertinoIcons.lock, 'Đổi mật khẩu', () =>
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen()))),
                      const Divider(height: 1),
                      _menuTile(context, Icons.payment, 'Liên kết ZaloPay',
                          () => Navigator.push(context, MaterialPageRoute(builder: (_) => ZaloPayScreen(currentUser: user))),
                          trailing: user.paymentMethods['zalopay'] == true
                              ? Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(6)),
                                  child: Text('Đã liên kết',
                                      style: GoogleFonts.roboto(fontSize: 12, color: Colors.blue[700], fontWeight: FontWeight.bold)),
                                )
                              : null),
                      const Divider(height: 1),
                      _menuTile(context, CupertinoIcons.time, 'Lịch sử chuyến đi', () =>
                          Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen(userId: user.uid)))),
                      const Divider(height: 1),
                      _menuTile(context, CupertinoIcons.phone, 'Trung tâm hỗ trợ', () {}),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Logout
                ElevatedButton(
                  onPressed: () async {
                    await authService.logout();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[50],
                    foregroundColor: Colors.red[700],
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    minimumSize: const Size(double.infinity, 50),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('ĐĂNG XUẤT', style: GoogleFonts.roboto(fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showTopUp(BuildContext context, String uid, FirebaseService fb) {
    final amounts = [50000.0, 100000.0, 200000.0, 300000.0, 500000.0];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Nạp tiền vào ví', style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: amounts.map((a) => ElevatedButton(
                onPressed: () async {
                  await fb.topUpBalance(uid, a);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('✅ Đã nạp ${_formatMoney(a)} vào ví!'), backgroundColor: Colors.green),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  foregroundColor: AppTheme.primaryColor,
                  elevation: 0,
                ),
                child: Text(_formatMoney(a), style: GoogleFonts.roboto(fontWeight: FontWeight.bold)),
              )).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String title, VoidCallback onTap, {Widget? trailing}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(icon, color: AppTheme.primaryColor, size: 20),
      ),
      title: Text(title, style: GoogleFonts.roboto(fontWeight: FontWeight.w500, fontSize: 15)),
      trailing: trailing ?? const Icon(CupertinoIcons.chevron_right, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  static String _formatMoney(double amount) {
    final rounded = amount.round();
    if (rounded >= 1000) {
      return '${(rounded ~/ 1000)},${(rounded % 1000).toString().padLeft(3, '0')} đ';
    }
    return '$rounded đ';
  }
}
