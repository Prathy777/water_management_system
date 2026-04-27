import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/alert_model.dart';
import '../providers/alert_provider.dart';
import '../providers/theme_provider.dart';
import '../../core/constants.dart';

class AlertsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProv = Provider.of<ThemeProvider>(context);
    final isDark = themeProv.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.background;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Enterprise Alerts'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AlertProvider>(
        builder: (context, alertProv, _) {
          final pending = alertProv.pendingAlerts;
          final resolved = alertProv.resolvedAlerts;

          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                TabBar(
                  labelColor: AppColors.primary,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: AppColors.primary,
                  tabs: const [
                    Tab(text: 'Pending'),
                    Tab(text: 'Resolved'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildAlertsList(context, pending, alertProv, true, isDark),
                      _buildAlertsList(context, resolved, alertProv, false, isDark),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAlertsList(BuildContext context, List<AlertModel> alerts, AlertProvider service, bool isPending, bool isDark) {
    if (alerts.isEmpty) {
      return Center(child: Text('No alerts found.', style: TextStyle(color: isDark ? Colors.white : AppColors.textDark)));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final alert = alerts[index];
        final urgencyColor = _getUrgencyColor(alert.urgency);
        final cardColor = isDark ? const Color(0xFF2A2A40) : Colors.white;
        final textColor = isDark ? Colors.white : AppColors.textDark;

        return Card(
          color: cardColor,
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: urgencyColor, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${alert.wing} - ${alert.issueType}',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: urgencyColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        alert.urgency.toUpperCase(),
                        style: TextStyle(color: urgencyColor, fontWeight: FontWeight.bold, fontSize: 10),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(alert.description, style: TextStyle(color: textColor)),
                const SizedBox(height: 8),
                Text(
                  _formatDate(alert.timestamp),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                if (isPending) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
                      ),
                      onPressed: () {
                        service.markResolved(alert.id);
                      },
                      child: const Text('Acknowledge & Mark Resolved'),
                    ),
                  ),
                ]
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getUrgencyColor(String urgency) {
    switch (urgency) {
      case 'High': return AppColors.alert;
      case 'Medium': return Colors.orange;
      case 'Low': return Colors.green;
      default: return Colors.blue;
    }
  }

  String _formatDate(String isoString) {
    try {
      final date = DateTime.parse(isoString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoString;
    }
  }
}
