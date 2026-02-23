import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constant/app_colors.dart';
import 'constant/app_strings.dart';
import 'constant/supabase_constants.dart';
import 'screens/home/home_page.dart';
import 'screens/login/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: SupabaseConstants.supabaseUrl,
    anonKey: SupabaseConstants.supabaseAnonKey,
  );

  runApp(const ProviderScope(child: TrustLinkApp()));
}

/// Global navigator key so the auth listener can navigate without context.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class TrustLinkApp extends StatefulWidget {
  const TrustLinkApp({super.key});

  @override
  State<TrustLinkApp> createState() => _TrustLinkAppState();
}

class _TrustLinkAppState extends State<TrustLinkApp> {
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      authState,
    ) {
      final event = authState.event;
      if (event == AuthChangeEvent.signedOut ||
          event == AuthChangeEvent.tokenRefreshed &&
              authState.session == null) {
        // Session expired or user signed out from another device —
        // redirect to login.
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = Supabase.instance.client.auth.currentUser != null;

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: AppColors.primary,
        scaffoldBackgroundColor: AppColors.surface,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: isLoggedIn ? const HomePage() : const LoginScreen(),
    );
  }
}
