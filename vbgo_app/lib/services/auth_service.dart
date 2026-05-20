import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

/// Handles all Firebase Authentication and user profile operations.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  User? get currentUser => _auth.currentUser;
  String? get currentUid => _auth.currentUser?.uid;

  // Convert phone number to internal email format for Firebase Auth
  String _phoneToEmail(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return '$digits@vbgo.app';
  }

  /// Register a new user with phone + password.
  /// Saves user info to Firebase Realtime Database under /users/{uid}.
  Future<UserModel?> register({
    required String name,
    required String phone,
    required String cccd,
    required String password,
  }) async {
    try {
      final email = _phoneToEmail(phone);

      // Check if CCCD already exists
      final cccdCheck = await _db.ref('/users').orderByChild('cccd').equalTo(cccd).get();
      if (cccdCheck.exists) {
        throw Exception('CCCD đã được đăng ký với tài khoản khác');
      }

      // Check if phone already exists
      final phoneCheck = await _db.ref('/users').orderByChild('phone').equalTo(phone).get();
      if (phoneCheck.exists) {
        throw Exception('Số điện thoại đã được đăng ký với tài khoản khác');
      }

      // Create Firebase Auth account
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;
      final now = DateTime.now().toIso8601String();

      final user = UserModel(
        uid: uid,
        name: name,
        phone: phone,
        cccd: cccd,
        email: email,
        balance: 300000, // Default balance 300k for testing
        paymentMethods: {},
        createdAt: now,
      );

      // Save to Realtime Database
      await _db.ref('/users/$uid').set(user.toMap());

      debugPrint('AuthService: Registered user $uid');
      return user;
    } on FirebaseAuthException catch (e) {
      debugPrint('AuthService register error: ${e.code} - ${e.message}');
      throw Exception(_mapAuthError(e.code));
    }
  }

  /// Login with phone + password.
  Future<UserModel?> login({
    required String phone,
    required String password,
  }) async {
    try {
      final email = _phoneToEmail(phone);
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;
      final snapshot = await _db.ref('/users/$uid').get();

      if (snapshot.exists) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
        return UserModel.fromMap(uid, data);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('AuthService login error: ${e.code}');
      throw Exception(_mapAuthError(e.code));
    }
  }

  /// Fetch current user data from Firebase.
  Future<UserModel?> getCurrentUserData() async {
    final uid = currentUid;
    if (uid == null) return null;

    final snapshot = await _db.ref('/users/$uid').get();
    if (snapshot.exists) {
      return UserModel.fromMap(uid, Map<dynamic, dynamic>.from(snapshot.value as Map));
    }
    return null;
  }

  /// Stream of current user data for real-time balance updates.
  Stream<UserModel?> get userStream {
    final uid = currentUid;
    if (uid == null) return Stream.value(null);
    return _db.ref('/users/$uid').onValue.map((event) {
      if (event.snapshot.exists) {
        return UserModel.fromMap(uid, Map<dynamic, dynamic>.from(event.snapshot.value as Map));
      }
      return null;
    });
  }

  /// Change password. Requires re-authentication.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Chưa đăng nhập');

    // Re-authenticate
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  /// Update user profile info in Firebase.
  Future<void> updateProfile({String? name, String? phone}) async {
    final uid = currentUid;
    if (uid == null) return;

    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (phone != null) updates['phone'] = phone;

    if (updates.isNotEmpty) {
      await _db.ref('/users/$uid').update(updates);
    }
  }

  /// Add ZaloPay as payment method.
  Future<void> addZaloPay() async {
    final uid = currentUid;
    if (uid == null) return;
    await _db.ref('/users/$uid/paymentMethods/zalopay').set(true);
  }

  /// Logout.
  Future<void> logout() async {
    await _auth.signOut();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Số điện thoại đã được đăng ký';
      case 'weak-password':
        return 'Mật khẩu quá yếu (tối thiểu 6 ký tự)';
      case 'invalid-email':
        return 'Số điện thoại không hợp lệ';
      case 'user-not-found':
        return 'Tài khoản không tồn tại';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Số điện thoại hoặc mật khẩu không đúng';
      case 'too-many-requests':
        return 'Quá nhiều lần thử. Vui lòng thử lại sau';
      default:
        return 'Lỗi xác thực: $code';
    }
  }
}
