import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../core/constants.dart';
import 'login_view.dart';
import 'admin_view.dart';
import 'user_view.dart';
import 'super_admin_view.dart';

class SplashView extends StatefulWidget {
  @override
  _SplashViewState createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkStatus();
    });
  }

  void _checkStatus() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    while(authProv.isLoading) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    
    final user = authProv.currentUser;

    if (user != null) {
      if (user.role == 'super_admin') {
         Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => SuperAdminView()));
      } else if (user.role == 'admin') {
         Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => AdminView()));
      } else {
         Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => UserView(user: user)));
      }
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LoginView()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.water_drop, size: 80, color: AppColors.primary),
            const SizedBox(height: 20),
            Text(AppConstants.appName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 20),
            CircularProgressIndicator(color: AppColors.secondary),
          ],
        ),
      ),
    );
  }
}
