import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'models/user_model.dart';
import 'screens/home/home_screen.dart';
import 'screens/map_tab.dart';
import 'screens/qr_tab.dart';
import 'screens/profile/profile_screen.dart';
import 'theme/app_theme.dart';

class MainScreen extends StatefulWidget {
  final UserModel currentUser;
  const MainScreen({super.key, required this.currentUser});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeScreen(currentUser: widget.currentUser),
      const MapTab(),
      const SizedBox.shrink(), // Placeholder for QR FAB center
      ProfileScreen(currentUser: widget.currentUser),
    ];
  }

  void _openQR() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QRTab(currentUser: widget.currentUser),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.secondaryColor,
        elevation: 4,
        child: const Icon(CupertinoIcons.qrcode_viewfinder, size: 30, color: Colors.white),
        onPressed: _openQR,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        clipBehavior: Clip.antiAlias,
        child: BottomNavigationBar(
          currentIndex: _currentIndex > 1 ? _currentIndex : _currentIndex,
          onTap: (index) {
            if (index == 2) {
              _openQR();
            } else {
              setState(() => _currentIndex = index > 2 ? index - 1 : index);
            }
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.home), label: 'Trang chủ'),
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.map), label: 'Bản đồ'),
            BottomNavigationBarItem(
                icon: Icon(Icons.qr_code, color: Colors.transparent), label: 'Quét'),
            BottomNavigationBarItem(icon: Icon(CupertinoIcons.person), label: 'Tài khoản'),
          ],
        ),
      ),
    );
  }
}
