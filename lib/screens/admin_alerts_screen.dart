import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/alert_provider.dart';
import '../utils/constants.dart';
import '../widgets/alert_card.dart';

class AdminAlertsScreen extends StatelessWidget {
  const AdminAlertsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('System Alerts'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Resolved'),
            ],
          ),
        ),
        body: Consumer<AlertProvider>(
          builder: (context, alertProvider, child) {
            return TabBarView(
              children: [
                _buildAlertList(alertProvider.pendingAlerts),
                _buildAlertList(alertProvider.resolvedAlerts),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAlertList(List alerts) {
    if (alerts.isEmpty) {
      return const Center(
        child: Text(
          'No alerts found',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        return AlertCard(alert: alerts[index]);
      },
    );
  }
}
