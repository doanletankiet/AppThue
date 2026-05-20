import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../models/bike_model.dart';
import '../models/station_model.dart';
import '../models/trip_model.dart';

/// Handles all Firebase Realtime Database operations for bikes, stations, and trips.
class FirebaseService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // ===== HARDWARE CONTROL (ESP32) =====

  Future<void> unlockBike() async {
    try {
      await _db.ref('/statuskey').set('mở khóa');
      debugPrint('FirebaseService: Unlocked bike (ESP32 command sent)');
    } catch (e) {
      debugPrint('Error unlocking: $e');
    }
  }

  Future<void> lockBike() async {
    try {
      await _db.ref('/statuskey').set('đóng khóa');
      debugPrint('FirebaseService: Locked bike (ESP32 command sent)');
    } catch (e) {
      debugPrint('Error locking: $e');
    }
  }

  /// Real-time stream of vehicle fall condition from ESP32
  Stream<String> get vehicleConditionStream {
    return _db.ref('/VehicleCondition').onValue.map((event) {
      return event.snapshot.value?.toString() ?? 'Bình thường';
    });
  }

  /// Real-time stream of GPS location from ESP32
  Stream<Map<String, double>> get locationStream {
    return _db.ref('/Location').onValue.map((event) {
      final map = event.snapshot.value;
      if (map != null && map is Map) {
        final lat = map['Lat'];
        final lng = map['Lng'];
        if (lat != null && lng != null) {
          return {
            'lat': (lat as num).toDouble(),
            'lng': (lng as num).toDouble(),
          };
        }
      }
      return {'lat': 10.870094, 'lng': 106.803087}; // Default ĐHQG location
    });
  }

  // ===== STATIONS =====

  /// Fetch all stations from Firebase
  Future<List<StationModel>> getStations() async {
    try {
      final snapshot = await _db.ref('/stations').get();
      if (!snapshot.exists || snapshot.value == null) return [];

      final map = Map<dynamic, dynamic>.from(snapshot.value as Map);
      return map.entries.map((e) {
        return StationModel.fromMap(e.key, Map<dynamic, dynamic>.from(e.value as Map));
      }).toList();
    } catch (e) {
      debugPrint('Error getting stations: $e');
      return [];
    }
  }

  // ===== BIKES =====

  /// Real-time stream of all bikes
  Stream<List<BikeModel>> get bikesStream {
    return _db.ref('/bikes').onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) return [];
      final map = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
      return map.entries.map((e) {
        return BikeModel.fromMap(e.key, Map<dynamic, dynamic>.from(e.value as Map));
      }).toList();
    });
  }

  /// Get bikes for a specific station
  Stream<List<BikeModel>> bikesForStation(String stationId) {
    return bikesStream.map((bikes) =>
        bikes.where((b) => b.stationId == stationId).toList());
  }

  /// Update bike location from ESP32 GPS (for the linked bike)
  Future<void> updateBikeLocationFromEsp32(String bikeId, double lat, double lng) async {
    try {
      await _db.ref('/bikes/$bikeId').update({'lat': lat, 'lng': lng});
    } catch (e) {
      debugPrint('Error updating bike location: $e');
    }
  }

  // ===== RENTING LOGIC =====

  /// Start renting a bike: update bike status + send unlock command to ESP32
  Future<void> startRenting({
    required String bikeId,
    required String userId,
    required bool isEsp32,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.ref('/bikes/$bikeId').update({
      'status': BikeStatus.renting,
      'currentUserId': userId,
      'tripStartTime': now,
    });

    // Only send ESP32 command if this is the hardware bike
    if (isEsp32) {
      await unlockBike();
    }

    debugPrint('FirebaseService: Started renting bike $bikeId');
  }

  /// End renting: calculate cost, update bike, deduct balance, save trip
  /// Returns cost in VND
  Future<double> endRenting({
    required String bikeId,
    required String userId,
    required int startTime,
    required int pricePerHour,
    required String bikeName,
    required String stationName,
    required String paymentMethod,
    required bool isEsp32,
  }) async {
    final endTime = DateTime.now().millisecondsSinceEpoch;

    // Calculate cost: 5000/hour, minimum 1 minute
    final durationMs = endTime - startTime;
    final durationHours = durationMs / 3600000.0;
    final cost = (durationHours * pricePerHour).roundToDouble();
    final minCost = (pricePerHour / 60).roundToDouble(); // 1 minute minimum

    final finalCost = cost < minCost ? minCost : cost;

    // Reset bike status
    await _db.ref('/bikes/$bikeId').update({
      'status': BikeStatus.available,
      'currentUserId': null,
      'tripStartTime': null,
    });

    // Deduct from user balance
    final balanceSnapshot = await _db.ref('/users/$userId/balance').get();
    final currentBalance = (balanceSnapshot.value as num?)?.toDouble() ?? 0;
    final newBalance = (currentBalance - finalCost).clamp(0, double.infinity);
    await _db.ref('/users/$userId/balance').set(newBalance);

    // Save trip to history
    final tripRef = _db.ref('/trips/$userId').push();
    final trip = TripModel(
      id: tripRef.key!,
      userId: userId,
      bikeId: bikeId,
      bikeName: bikeName,
      stationName: stationName,
      startTime: startTime,
      endTime: endTime,
      cost: finalCost,
      paymentMethod: paymentMethod,
      status: 'completed',
    );
    await tripRef.set(trip.toMap());

    // Lock ESP32 if hardware bike
    if (isEsp32) {
      await lockBike();
    }

    debugPrint('FirebaseService: Trip ended. Cost: $finalCost VND, Balance: $newBalance');
    return finalCost;
  }

  // ===== TRIPS / HISTORY =====

  /// Get trip history for a user
  Future<List<TripModel>> getTripHistory(String userId) async {
    try {
      final snapshot = await _db.ref('/trips/$userId').orderByChild('startTime').get();
      if (!snapshot.exists || snapshot.value == null) return [];

      final map = Map<dynamic, dynamic>.from(snapshot.value as Map);
      final trips = map.entries.map((e) {
        return TripModel.fromMap(e.key, Map<dynamic, dynamic>.from(e.value as Map));
      }).toList();

      // Sort descending by startTime (newest first)
      trips.sort((a, b) => b.startTime.compareTo(a.startTime));
      return trips;
    } catch (e) {
      debugPrint('Error getting trip history: $e');
      return [];
    }
  }

  // ===== WALLET =====

  /// Add balance to user wallet (mock ZaloPay top-up)
  Future<void> topUpBalance(String userId, double amount) async {
    final snapshot = await _db.ref('/users/$userId/balance').get();
    final current = (snapshot.value as num?)?.toDouble() ?? 0;
    await _db.ref('/users/$userId/balance').set(current + amount);
  }
}
