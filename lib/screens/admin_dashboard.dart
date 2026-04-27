import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wing_provider.dart';
import '../providers/alert_provider.dart';
import '../utils/constants.dart';
import '../widgets/wing_card.dart';
import 'settings_screen.dart';
import 'admin_alerts_screen.dart';
import 'analytics_screen.dart';
import 'hardware_dashboard.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.memory),
            tooltip: 'Hardware Dashboard',
            onPressed: () {
              Navigator.push(
                context, MaterialPageRoute(builder: (_) => const HardwareDashboard())
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AnalyticsScreen())
              );
            },
          ),
          Consumer<AlertProvider>(
            builder: (context, alertProvider, child) {
              final pendingCount = alertProvider.pendingAlerts.length;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {
                      Navigator.push(
                        context, MaterialPageRoute(builder: (_) => const AdminAlertsScreen())
                      );
                    },
                  ),
                  if (pendingCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.alert,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          pendingCount.toString(),
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    )
                ],
              );
            }
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context, MaterialPageRoute(builder: (_) => const SettingsScreen())
              );
            },
          )
        ],
      ),
      body: Consumer<WingProvider>(
        builder: (context, wingProvider, child) {
          if (wingProvider.wings.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: wingProvider.wings.length,
            itemBuilder: (context, index) {
              return WingCard(
                wing: wingProvider.wings[index],
                isAdmin: true,
              );
            },
          );
        },
      ),
    );
  }
}
