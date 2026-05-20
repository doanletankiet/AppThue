/// Model for user data stored in Firebase under /users/{uid}
class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String cccd;
  final String email;
  final double balance;
  final Map<String, bool> paymentMethods;
  final String createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.cccd,
    required this.email,
    required this.balance,
    this.paymentMethods = const {},
    required this.createdAt,
  });

  factory UserModel.fromMap(String uid, Map<dynamic, dynamic> map) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      cccd: map['cccd'] ?? '',
      email: map['email'] ?? '',
      balance: (map['balance'] ?? 0).toDouble(),
      paymentMethods: Map<String, bool>.from(map['paymentMethods'] ?? {}),
      createdAt: map['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'cccd': cccd,
      'email': email,
      'balance': balance,
      'paymentMethods': paymentMethods,
      'createdAt': createdAt,
    };
  }

  UserModel copyWith({double? balance, String? name, String? phone, Map<String, bool>? paymentMethods}) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      cccd: cccd,
      email: email,
      balance: balance ?? this.balance,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      createdAt: createdAt,
    );
  }
}
