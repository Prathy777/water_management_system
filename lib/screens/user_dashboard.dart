import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/wing_provider.dart';
import '../utils/constants.dart';
import '../widgets/wing_card.dart';
import '../widgets/custom_button.dart';
import '../widgets/contact_card.dart';
import 'settings_screen.dart';
import 'raise_alert_screen.dart';

class UserDashboard extends StatelessWidget {
  const UserDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${user?.username ?? 'User'}'),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        actions: [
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

          final myWing = wingProvider.getWingByName(user?.assignedWing ?? '');
          
          if (myWing == null) {
            return const Center(child: Text("Assigned wing not found"));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Wing Status',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                WingCard(
                  wing: myWing,
                  isAdmin: false,
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Report Issue',
                  isPrimary: false,
                  onPressed: () {
                    Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (_) => RaiseAlertScreen(wingName: myWing.name))
                    );
                  },
                ),
                const SizedBox(height: 32),
                const Text(
                  'Admin Contacts',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                const ContactCard(title: 'Secretary', phone: '+91 98765 43210'),
                const SizedBox(height: 12),
                const ContactCard(title: 'Gate Warden', phone: '+91 91234 56789'),
              ],
            ),
          );
        },
      ),
    );
  }
}
