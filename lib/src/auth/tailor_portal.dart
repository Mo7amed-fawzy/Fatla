import 'package:flutter/material.dart';

import '../orders/tailor_orders_screen.dart';
import 'auth_screen.dart';
import 'customer_session_gate.dart';
import 'tailor_session.dart';

class TailorPortal extends StatefulWidget {
  const TailorPortal({super.key});

  @override
  State<TailorPortal> createState() => _TailorPortalState();
}

class _TailorPortalState extends State<TailorPortal> {
  bool _authorized = tailorSession.isSignedIn;
  bool _leaving = false;

  Future<void> _login(String username, String password) async {
    await tailorSession.signIn(username, password);
    if (mounted) setState(() => _authorized = true);
  }

  Future<void> _logout() async {
    if (_leaving) return;
    _leaving = true;
    try {
      await tailorSession.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (context) => const CustomerSessionGate(),
        ),
        (route) => false,
      );
    } catch (_) {
      _leaving = false;
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) => _authorized
      ? TailorOrdersScreen(client: tailorSession.client, onLogout: _logout)
      : AuthScreen(
          onLogin: _login,
          onBack: () => Navigator.of(context).maybePop(),
        );
}
