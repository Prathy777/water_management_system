import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/alert_model.dart';
import '../providers/alert_provider.dart';
import '../utils/constants.dart';
import 'package:intl/intl.dart';

class AlertCard extends StatelessWidget {
  final AlertModel alert;

  const AlertCard({Key? key, required this.alert}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final DateTime time = DateTime.parse(alert.timestamp);
    final String formattedTime = DateFormat('MMM dd, hh:mm a').format(time);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isDark ? AppColors.cardDark : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: alert.urgency == 'High' 
                        ? AppColors.alert.withOpacity(0.1)
                        : AppColors.alertMedium.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    alert.urgency,
                    style: TextStyle(
                      color: alert.urgency == 'High' ? AppColors.alert : AppColors.alertMedium,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  formattedTime,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${alert.wing} - ${alert.issueType}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              alert.description,
              style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[700]),
            ),
            if (!alert.isResolved) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    context.read<AlertProvider>().markResolved(alert.id);
                  },
                  icon: const Icon(Icons.check_circle, color: AppColors.secondary),
                  label: const Text(
                    'Mark Resolved',
                    style: TextStyle(color: AppColors.secondary),
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
