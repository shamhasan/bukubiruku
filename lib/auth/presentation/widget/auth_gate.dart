import 'package:flutter/material.dart';
import 'package:money_tracker_app/auth/presentation/provider/auth_provider.dart';
import 'package:money_tracker_app/auth/presentation/screens/pin_lock_screen.dart';
import 'package:money_tracker_app/auth/presentation/screens/setup_pin_screen.dart';
import 'package:money_tracker_app/transaction/presentation/screen/home_screen.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<AuthProvider>().checkSession();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (authProvider.currentUser == null) {
          return const SetupPinScreen();
        }

        if (!authProvider.isUnlocked) {
          return const PinLockScreen();
        }

        return const HomeScreen();
      },
    );
  }
}
