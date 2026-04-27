import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/wing_model.dart';
import '../providers/wing_provider.dart';
import '../hardware/iot_provider.dart';
import '../utils/constants.dart';
import 'water_level_indicator.dart';

class WingCard extends StatelessWidget {
  final WingModel wing;
  final bool isAdmin;

  const WingCard({
    Key? key,
    required this.wing,
    this.isAdmin = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Listen to IotProvider to know if hardware is connected
    final iotProvider = context.watch<IotProvider>();
    final isLive = iotProvider.isDemoMode;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? AppColors.cardDark : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hardware Badges Row
            if (isLive)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    _buildBadge('LIVE SENSOR', Colors.green),
                    const SizedBox(width: 8),
                    _buildBadge('ARDUINO', Colors.blue),
                    const Spacer(),
                    const Icon(Icons.wifi, size: 16, color: Colors.green),
                    const SizedBox(width: 4),
                    const Text('98%', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
              ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  wing.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                WaterLevelIndicator(percentage: wing.waterLevel),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.timer,
                      size: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      wing.isMotorOn 
                        ? 'Est. Full: ${wing.estimatedTime} min'
                        : 'Est. Empty: ${wing.estimatedTime} min',
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                if (isLive && iotProvider.latestSensorData.containsKey(wing.name))
                  Text(
                    'Updated: ${iotProvider.latestSensorData[wing.name]!.timestamp.substring(11, 19)}',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Motor Status',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          wing.isMotorOn ? 'ON' : 'OFF',
                          style: TextStyle(
                            color: wing.isMotorOn ? AppColors.secondary : AppColors.alert,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (isLive && wing.isMotorOn && wing.motorMode != 'Manual') ...[
                          const SizedBox(width: 8),
                          _buildBadge('AUTO-ON', AppColors.secondary),
                        ]
                      ],
                    )
                  ],
                ),
                if (isAdmin)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Mode',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      DropdownButton<String>(
                        value: wing.motorMode,
                        underline: const SizedBox(),
                        items: ['Auto', 'Smart', 'Manual']
                            .map((mode) => DropdownMenuItem(
                                  value: mode,
                                  child: Text(mode),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            context.read<WingProvider>().setMotorMode(wing.id, val);
                          }
                        },
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Mode',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(wing.motorMode),
                    ],
                  ),
              ],
            ),
            if (isAdmin && wing.motorMode == 'Manual') ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('Manual Control: '),
                  Switch(
                    value: wing.isMotorOn,
                    activeColor: AppColors.secondary,
                    onChanged: (val) {
                      context.read<WingProvider>().toggleMotor(wing.id, val);
                    },
                  ),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}
