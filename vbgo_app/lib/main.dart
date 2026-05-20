import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'theme/app_theme.dart';
import 'screens/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCgIdFXjjgRoym-zGAH3STrGZws1MnVTD8",
        appId: "1:78988661823:web:6a0527d2ea75a3f4b2548a",
        messagingSenderId: "78988661823",
        projectId: "thuexedap-fb1fa",
        databaseURL: "https://thuexedap-fb1fa-default-rtdb.asia-southeast1.firebasedatabase.app",
      ),
    );
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }

  runApp(const VBGOApp());
}

class VBGOApp extends StatelessWidget {
  const VBGOApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VBGO - Thuê Xe Đạp',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
    );
  }
}
