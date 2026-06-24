import 'package:agrivision_farmer_mobile/screens/auth/login_screen.dart';
import 'package:agrivision_farmer_mobile/screens/auth/register_screen.dart';
import 'package:agrivision_farmer_mobile/screens/shell_screen.dart';
import 'package:agrivision_farmer_mobile/screens/splash_screen.dart';
import 'package:agrivision_farmer_mobile/state/app_state.dart';
import 'package:agrivision_farmer_mobile/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AgriVisionFarmerApp());
}

class AgriVisionFarmerApp extends StatelessWidget {
  const AgriVisionFarmerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..initialize(),
      child: MaterialApp(
        title: 'AgriVision Farmer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        initialRoute: SplashScreen.routeName,
        routes: {
          SplashScreen.routeName: (_) => const SplashScreen(),
          RegisterScreen.routeName: (_) => const RegisterScreen(),
          LoginScreen.routeName: (_) => const LoginScreen(),
          ShellScreen.routeName: (_) => const ShellScreen(),
        },
      ),
    );
  }
}
