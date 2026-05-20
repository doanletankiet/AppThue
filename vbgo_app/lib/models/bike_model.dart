/// Bike status constants
class BikeStatus {
  static const String available = 'sẵn sàng';
  static const String renting = 'đang thuê';
  static const String broken = 'hỏng';
}

/// Model for a bike stored in Firebase under /bikes/{bikeId}
class BikeModel {
  final String id;
  final String name;
  final String stationId;
  final String status;
  final int pricePerHour;
  final double lat;
  final double lng;
  final String? currentUserId;
  final int? tripStartTime; // Unix timestamp ms
  final bool isEsp32;

  BikeModel({
    required this.id,
    required this.name,
    required this.stationId,
    required this.status,
    required this.pricePerHour,
    required this.lat,
    required this.lng,
    this.currentUserId,
    this.tripStartTime,
    this.isEsp32 = false,
  });

  bool get isAvailable => status == BikeStatus.available;
  bool get isRenting => status == BikeStatus.renting;
  bool get isBroken => status == BikeStatus.broken;

  factory BikeModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return BikeModel(
      id: id,
      name: map['name'] ?? '',
      stationId: map['stationId'] ?? '',
      status: map['status'] ?? BikeStatus.available,
      pricePerHour: (map['pricePerHour'] ?? 5000).toInt(),
      lat: (map['lat'] ?? 0.0).toDouble(),
      lng: (map['lng'] ?? 0.0).toDouble(),
      currentUserId: map['currentUserId'],
      tripStartTime: map['tripStartTime'],
      isEsp32: map['isEsp32'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'stationId': stationId,
      'status': status,
      'pricePerHour': pricePerHour,
      'lat': lat,
      'lng': lng,
      'currentUserId': currentUserId,
      'tripStartTime': tripStartTime,
      'isEsp32': isEsp32,
    };
  }
}
