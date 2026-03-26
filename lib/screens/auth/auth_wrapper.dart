import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import '../dashboard/main_dashboard.dart';
import '../onboarding/mascot_intro_screen.dart';
import '../onboarding/entry_gate_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (!state.hasChosenEntry) {
      return const EntryGateScreen();
    }

    if (!state.hasSeenIntro) {
      return const MascotIntroScreen();
    }

    if (state.isAuthenticated) {
      return const MainDashboardScreen();
    } else {
      return state.wantsSignup ? const SignupScreen() : const LoginScreen();
    }
  }
}
