import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../../core/constants.dart';
import '../components/custom_button.dart';
import 'login_view.dart';

class SettingsView extends StatelessWidget {
  final String role;
  
  const SettingsView({Key? key, required this.role}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProv = Provider.of<ThemeProvider>(context);
    final isDark = themeProv.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.background;
    final cardColor = isDark ? const Color(0xFF2A2A40) : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textDark;

    Color appBarColor = AppColors.secondary;
    if (role == 'admin') appBarColor = AppColors.primary;
    if (role == 'super_admin') appBarColor = Colors.purple;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: appBarColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.05), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Dark Mode', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                  Switch(
                    value: isDark,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      themeProv.toggleTheme();
                    },
                  ),
                ],
              ),
            ),
            const Spacer(),
            CustomButton(
              text: 'Log Out',
              isPrimary: false,
              onPressed: () async {
                final authProv = Provider.of<AuthProvider>(context, listen: false);
                await authProv.logout();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => LoginView()),
                  (route) => false,
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
