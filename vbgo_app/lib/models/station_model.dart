/// Model for a station stored in Firebase under /stations/{stationId}
class StationModel {
  final String id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String phone;

  StationModel({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.phone,
  });

  factory StationModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return StationModel(
      id: id,
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      lat: (map['lat'] ?? 0.0).toDouble(),
      lng: (map['lng'] ?? 0.0).toDouble(),
      phone: map['phone'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'lat': lat,
      'lng': lng,
      'phone': phone,
    };
  }
}
