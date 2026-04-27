import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../hardware/iot_provider.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';

class HardwareDashboard extends StatelessWidget {
  const HardwareDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IoT Hardware Dashboard'),
        backgroundColor: Colors.blueGrey[800],
        foregroundColor: Colors.white,
      ),
      body: Consumer<IotProvider>(
        builder: (context, iotProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blueGrey, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'DEMO MODE (HARDWARE SIMULATION)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'When Demo Mode is enabled, the virtual Arduino starts reading virtual sensors and sending JSON to the cloud via virtual ESP8266.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.blueGrey),
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: iotProvider.isDemoMode ? 'STOP SIMULATION' : 'START HARDWARE SIMULATION',
                        isPrimary: !iotProvider.isDemoMode,
                        onPressed: () {
                          iotProvider.toggleDemoMode(!iotProvider.isDemoMode);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Hardware Connection Status',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildStatusRow('Analog Water Sensors', iotProvider.isSensorConnected),
                _buildStatusRow('Arduino Uno Microcontroller', iotProvider.isArduinoConnected),
                _buildStatusRow('ESP8266 WiFi Module', iotProvider.isWifiConnected),
                _buildStatusRow('Cloud Database (Firebase)', iotProvider.isCloudConnected),
                const SizedBox(height: 32),
                const Text(
                  'Live Sensor Debug Data',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                if (!iotProvider.isDemoMode)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('Hardware is Offline. Enable Demo Mode to see live data.'),
                    ),
                  )
                else
                  ...iotProvider.latestSensorData.entries.map((entry) {
                    final sensor = entry.value;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.memory, color: AppColors.primary),
                        title: Text('${sensor.sensorId} (${sensor.wingId})'),
                        subtitle: Text('Level: ${sensor.waterLevelPercentage.toStringAsFixed(1)}% | Motor: ${sensor.motorStatus ? 'ON' : 'OFF'}'),
                        trailing: Text(
                          sensor.timestamp.substring(11, 19), // show time only
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                    );
                  }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusRow(String label, bool isConnected) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Row(
            children: [
              Text(
                isConnected ? 'ONLINE' : 'OFFLINE',
                style: TextStyle(
                  color: isConnected ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isConnected ? Colors.green : Colors.red,
                  boxShadow: isConnected ? [
                    BoxShadow(color: Colors.green.withOpacity(0.5), blurRadius: 8, spreadRadius: 2)
                  ] : [],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
