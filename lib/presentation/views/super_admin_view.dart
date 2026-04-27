import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tank_provider.dart';
import '../providers/theme_provider.dart';
import '../../core/constants.dart';
import '../components/wing_card.dart';
import 'analytics_view.dart';
import 'settings_view.dart';

class SuperAdminView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProv = Provider.of<ThemeProvider>(context);
    final isDark = themeProv.isDarkMode;

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.background;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Enterprise Super Admin Dashboard'),
        backgroundColor: Colors.purple, 
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => AnalyticsView()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsView(role: 'super_admin')));
            },
          )
        ],
      ),
      body: Consumer<TankProvider>(
        builder: (context, tankProv, child) {
          if (tankProv.societies.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: tankProv.societies.length,
            itemBuilder: (context, index) {
              final society = tankProv.societies[index];
              return Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0, top: 16.0),
                      child: Text(society.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : AppColors.textDark)),
                    ),
                    ...society.wings.map((w) => WingCard(wing: w, isAdmin: true)).toList()
                 ]
              );
            },
          );
        },
      ),
    );
  }
}
