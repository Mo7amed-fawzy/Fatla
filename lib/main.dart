import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/auth/customer_connect_screen.dart';
import 'src/orders/customer_orders_screen.dart';
import 'src/supabase_config.dart';
import 'src/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: projectUrl, publishableKey: publishableKey);
  runApp(const FatlaApp());
}

class FatlaApp extends StatelessWidget {
  const FatlaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'فتلة',
      debugShowCheckedModeBanner: false,
      theme: buildFatlaTheme(),
      locale: const Locale('ar', 'EG'),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const CustomerSessionGate(),
    );
  }
}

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
