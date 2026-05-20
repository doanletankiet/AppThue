/// Model for a trip stored in Firebase under /trips/{userId}/{tripId}
class TripModel {
  final String id;
  final String userId;
  final String bikeId;
  final String bikeName;
  final String stationName;
  final int startTime; // Unix ms
  final int? endTime;  // Unix ms
  final double cost;
  final String paymentMethod;
  final String status; // 'active', 'completed'

  TripModel({
    required this.id,
    required this.userId,
    required this.bikeId,
    required this.bikeName,
    required this.stationName,
    required this.startTime,
    this.endTime,
    required this.cost,
    required this.paymentMethod,
    required this.status,
  });

  /// Duration in minutes
  int get durationMinutes {
    final end = endTime ?? DateTime.now().millisecondsSinceEpoch;
    return ((end - startTime) / 60000).round();
  }

  factory TripModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return TripModel(
      id: id,
      userId: map['userId'] ?? '',
      bikeId: map['bikeId'] ?? '',
      bikeName: map['bikeName'] ?? '',
      stationName: map['stationName'] ?? '',
      startTime: (map['startTime'] ?? 0).toInt(),
      endTime: map['endTime'],
      cost: (map['cost'] ?? 0).toDouble(),
      paymentMethod: map['paymentMethod'] ?? 'Ví VBGO',
      status: map['status'] ?? 'completed',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'bikeId': bikeId,
      'bikeName': bikeName,
      'stationName': stationName,
      'startTime': startTime,
      'endTime': endTime,
      'cost': cost,
      'paymentMethod': paymentMethod,
      'status': status,
    };
  }
}
