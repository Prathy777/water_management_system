import '../models/sensor_model.dart';

/// VIVA MODE EXPLANATION:
/// This simulates Firebase Realtime Database/Firestore.
/// Used for keeping historical logs of the water system.
class FirebaseService {
  final List<SensorModel> _cloudLogs = [];

  Future<void> logWaterLevel(SensorModel data) async {
    // Simulate pushing to Firebase
    await Future.delayed(const Duration(milliseconds: 300));
    _cloudLogs.add(data);
    
    // Maintain max 100 logs in memory to prevent overflow in simulation
    if (_cloudLogs.length > 100) {
      _cloudLogs.removeAt(0);
    }
  }

  List<SensorModel> getRecentLogs() {
    return List.from(_cloudLogs.reversed);
  }
}
