import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../orders/tailor_orders_screen.dart';
import '../supabase_config.dart';
import 'auth_screen.dart';

class TailorPortal extends StatefulWidget {
  const TailorPortal({super.key});

  @override
  State<TailorPortal> createState() => _TailorPortalState();
}

class _TailorPortalState extends State<TailorPortal> {
  static const _username = 'ريمون';
  static const _accountEmail = 'f65771969@gmail.com';

  late final SupabaseClient _client = SupabaseClient(
    projectUrl,
    publishableKey,
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
  bool _authorized = false;
  bool _leaving = false;

  Future<void> _login(String username, String password) async {
    if (username != _username) {
      throw const AuthException('اسم المستخدم غير صحيح.');
    }
    await _client.auth.signInWithPassword(
      email: _accountEmail,
      password: password,
    );
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw const AuthException('حصلت مشكلة في تسجيل الدخول. جرّب تاني.');
      }
      final accounts = await _client
          .from('tailor_accounts')
          .select('user_id')
          .eq('user_id', userId)
          .limit(1);
      if (accounts.isEmpty) {
        throw const AuthException('الحساب ده مش حساب الخياط.');
      }
      if (mounted) setState(() => _authorized = true);
    } catch (_) {
      await _client.auth.signOut();
      rethrow;
    }
  }

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    try {
      if (_client.auth.currentUser != null) {
        await _client.auth.signOut();
      }
    } catch (_) {
      await _client.auth.signOut(scope: SignOutScope.local);
    } finally {
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    unawaited(_client.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: _authorized
        ? TailorOrdersScreen(client: _client, onExit: _leave)
        : AuthScreen(onLogin: _login, onBack: _leave),
  );
}
