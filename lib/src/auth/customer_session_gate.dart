import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../orders/customer_orders_screen.dart';
import 'customer_connect_screen.dart';

class CustomerSessionGate extends StatefulWidget {
  const CustomerSessionGate({super.key});

  @override
  State<CustomerSessionGate> createState() => _CustomerSessionGateState();
}

class _CustomerSessionGateState extends State<CustomerSessionGate> {
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (Supabase.instance.client.auth.currentUser == null) {
      _connect();
    }
  }

  Future<void> _connect() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.auth.signInAnonymously();
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'ما قدرناش نفتح مساحتك. اتأكد من الإنترنت وحاول تاني.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) =>
          Supabase.instance.client.auth.currentUser == null
          ? CustomerConnectScreen(busy: _busy, error: _error, onRetry: _connect)
          : const CustomerOrdersScreen(),
    );
  }
}
