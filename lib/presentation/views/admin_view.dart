import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tank_provider.dart';
import '../providers/alert_provider.dart';
import '../providers/theme_provider.dart';
import '../../core/constants.dart';
import '../components/wing_card.dart';
import 'settings_view.dart';
import 'alerts_view.dart';

class AdminView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProv = Provider.of<ThemeProvider>(context);
    final isDark = themeProv.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.background;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          Consumer<AlertProvider>(
            builder: (context, alertProv, child) {
              final pendingCount = alertProv.pendingAlerts.length;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => AlertsView()));
                    },
                  ),
                  if (pendingCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: AppColors.alert, shape: BoxShape.circle),
                        child: Text(pendingCount.toString(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    )
                ],
              );
            }
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsView(role: 'admin')));
            },
          )
        ],
      ),
      body: Consumer<TankProvider>(
        builder: (context, tankProv, child) {
          if (tankProv.societies.isEmpty) return const Center(child: CircularProgressIndicator());
          // Admin only sees their society (mocked as index 0)
          final society = tankProv.societies[0];
          
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: society.wings.length,
            itemBuilder: (context, index) {
              return WingCard(wing: society.wings[index], isAdmin: true);
            },
          );
        },
      ),
    );
  }
}
