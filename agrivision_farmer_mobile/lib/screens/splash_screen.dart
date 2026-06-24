import 'package:agrivision_farmer_mobile/screens/auth/login_screen.dart';
import 'package:agrivision_farmer_mobile/screens/auth/register_screen.dart';
import 'package:agrivision_farmer_mobile/screens/shell_screen.dart';
import 'package:agrivision_farmer_mobile/state/app_state.dart';
import 'package:agrivision_farmer_mobile/theme/app_theme.dart';
import 'package:agrivision_farmer_mobile/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const routeName = '/';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appState = context.watch<AppState>();
    if (!_navigated &&
        appState.initialized &&
        appState.backendStatus != BackendStatus.checking) {
      _navigated = true;
      Future<void>.delayed(const Duration(milliseconds: 650), () {
        if (!mounted) {
          return;
        }
        final nextRoute = appState.isLoggedIn
            ? ShellScreen.routeName
            : appState.profile == null
            ? RegisterScreen.routeName
            : LoginScreen.routeName;
        Navigator.of(context).pushReplacementNamed(nextRoute);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isOnline = appState.backendStatus == BackendStatus.online;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: AppTheme.forest,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.agriculture,
                  color: Colors.white,
                  size: 48,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'AgriVision Farmer',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 10),
              Text(
                'Visible soil condition and drought risk indicator',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              AppCard(
                child: Row(
                  children: [
                    _StatusDot(status: appState.backendStatus),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        appState.backendStatus == BackendStatus.checking
                            ? 'Checking analysis service...'
                            : isOnline
                            ? 'Analysis service connected'
                            : 'Online analysis unavailable. Offline AI is ready.',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.status});

  final BackendStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BackendStatus.checking => Colors.amber,
      BackendStatus.online => AppTheme.forest,
      BackendStatus.offline => Colors.redAccent,
    };
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
