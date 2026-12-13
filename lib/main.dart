import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'src/auth/customer_session_gate.dart';
import 'src/auth/tailor_portal.dart';
import 'src/auth/tailor_session.dart';
import 'src/supabase_config.dart';
import 'src/theme.dart';
import 'src/splash/fatla_splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadFatlaTheme();
  await Supabase.initialize(url: projectUrl, publishableKey: publishableKey);
  await tailorSession.restore();
  runApp(const FatlaApp());
}

class FatlaApp extends StatelessWidget {
  const FatlaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: fatlaThemeMode,
      builder: (context, mode, child) => MaterialApp(
        title: 'فتلة',
        debugShowCheckedModeBanner: false,
        theme: buildFatlaTheme(brightness: Brightness.light),
        darkTheme: buildFatlaTheme(brightness: Brightness.dark),
        themeMode: mode,
        locale: const Locale('ar', 'EG'),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: FatlaSplashScreen(
          child: tailorSession.isSignedIn
              ? const TailorPortal()
              : const CustomerSessionGate(),
        ),
      ),
    );
  }
}
