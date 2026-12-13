import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase_config.dart';

class TailorSession {
  TailorSession({SupabaseClient? client, SharedPreferencesAsync? preferences})
    : client = client ?? SupabaseClient(projectUrl, publishableKey),
      _preferences = preferences ?? SharedPreferencesAsync() {
    _authSubscription = this.client.auth.onAuthStateChange.listen((state) {
      if (_authorized && state.session != null) {
        _pendingSave = _pendingSave
            .then((_) async {
              if (_authorized) await _saveSession(state.session!);
            })
            .catchError((Object error) {});
      }
    }, onError: (Object error, StackTrace stackTrace) {});
  }

  static const _sessionKey = 'fatla_tailor_session';
  static const _username = 'ريمون';
  static const _accountEmail = 'f65771969@gmail.com';

  final SupabaseClient client;
  final SharedPreferencesAsync _preferences;
  late final StreamSubscription<AuthState> _authSubscription;
  Future<void> _pendingSave = Future<void>.value();
  bool _authorized = false;

  bool get isSignedIn => _authorized && client.auth.currentUser != null;

  Future<void> restore() async {
    final saved = await _preferences.getString(_sessionKey);
    if (saved == null) return;
    try {
      await client.auth.setInitialSession(saved);
      _authorized = client.auth.currentUser != null;
      if (client.auth.currentSession?.isExpired == true) {
        unawaited(_refreshRestoredSession());
      }
    } catch (_) {
      await _preferences.remove(_sessionKey);
    }
  }

  Future<void> signIn(String username, String password) async {
    if (username != _username) {
      throw const AuthException('اسم المستخدم غير صحيح.');
    }
    await client.auth.signInWithPassword(
      email: _accountEmail,
      password: password,
    );
    try {
      final userId = client.auth.currentUser?.id;
      if (userId == null) {
        throw const AuthException('حصلت مشكلة في تسجيل الدخول. جرّب تاني.');
      }
      final accounts = await client
          .from('tailor_accounts')
          .select('user_id')
          .eq('user_id', userId)
          .limit(1);
      if (accounts.isEmpty) {
        throw const AuthException('الحساب ده مش حساب الخياط.');
      }
      await _saveSession(client.auth.currentSession!);
      _authorized = true;
    } catch (_) {
      try {
        await client.auth.signOut(scope: SignOutScope.local);
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> signOut() async {
    _authorized = false;
    await _pendingSave;
    await _preferences.remove(_sessionKey);
    try {
      await client.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
  }

  Future<void> _saveSession(Session session) async {
    await _preferences.setString(_sessionKey, jsonEncode(session.toJson()));
  }

  Future<void> _refreshRestoredSession() async {
    try {
      await client.auth.refreshSession();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _authSubscription.cancel();
    await client.dispose();
  }
}

final tailorSession = TailorSession();
