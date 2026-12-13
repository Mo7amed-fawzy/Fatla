import 'dart:convert';

import 'package:fatla/src/auth/tailor_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('restores a saved tailor session without a network request', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final preferences = SharedPreferencesAsync();
    await preferences.setString(
      'fatla_tailor_session',
      jsonEncode({
        'access_token': 'saved-access-token',
        'refresh_token': 'saved-refresh-token',
        'token_type': 'bearer',
        'user': {'id': 'tailor-id'},
      }),
    );
    final session = TailorSession(
      client: SupabaseClient('https://example.supabase.co', 'test-key'),
      preferences: preferences,
    );

    await session.restore();

    expect(session.isSignedIn, isTrue);
    expect(session.client.auth.currentUser?.id, 'tailor-id');
    await session.dispose();
  });
}
