import 'dart:convert';
import '../models/sensor_model.dart';

/// VIVA MODE EXPLANATION:
/// This simulates an external REST API receiving the sensor data.
class ApiService {
  Future<bool> sendSensorData(SensorModel data) async {
    // Simulate network delay to the cloud
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Simulate successful HTTP 200 POST response
    // In real world: http.post(Uri.parse('api/v1/sensors'), body: jsonEncode(data.toJson()));
    return true;
  }

  Future<SensorModel?> fetchSensorData(String sensorId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Simulated GET request returning empty data for now
    return null; 
  }
}
