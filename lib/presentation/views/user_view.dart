import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/models/user_model.dart';
import '../providers/tank_provider.dart';
import '../providers/theme_provider.dart';
import '../../core/constants.dart';
import '../components/wing_card.dart';
import '../components/custom_button.dart';
import 'settings_view.dart';
import 'raise_alert_view.dart';

class UserView extends StatelessWidget {
  final UserModel user;

  const UserView({Key? key, required this.user}) : super(key: key);

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) await launchUrl(launchUri);
  }

  @override
  Widget build(BuildContext context) {
    final themeProv = Provider.of<ThemeProvider>(context);
    final isDark = themeProv.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.background;
    final textColor = isDark ? Colors.white : AppColors.textDark;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Welcome, ${user.username}'),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsView(role: 'user')));
            },
          )
        ],
      ),
      body: Consumer<TankProvider>(
        builder: (context, tankProv, child) {
          if (tankProv.societies.isEmpty) return const Center(child: CircularProgressIndicator());
          final myWing = tankProv.getWingByName(user.assignedWingId ?? '');
          if (myWing == null) return const Center(child: Text("Assigned wing not found"));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your Wing Status', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
                const SizedBox(height: 16),
                WingCard(wing: myWing, isAdmin: false),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Report Issue / Raise Alert',
                  isPrimary: false,
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => RaiseAlertView(wing: myWing)));
                  },
                ),
                const SizedBox(height: 32),
                Text('Admin Contacts', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
                const SizedBox(height: 16),
                _buildContactCard('Secretary', '+91 98765 43210', isDark),
                const SizedBox(height: 12),
                _buildContactCard('Gate Warden', '+91 91234 56789', isDark),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildContactCard(String title, String phone, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A40) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDark ? Colors.white : AppColors.textDark)),
              const SizedBox(height: 4),
              Text(phone, style: const TextStyle(color: Colors.grey)),
            ],
          ),
          IconButton(icon: const Icon(Icons.phone, color: AppColors.primary), onPressed: () => _makePhoneCall(phone)),
        ],
      ),
    );
  }
}
