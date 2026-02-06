import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'auth/auth_wrapper.dart';
import 'firebase_options.dart';

// 🌍 Localization
import 'l10n/app_localizations.dart';
import 'localization/app_language.dart';

// 🔌 Offline popup
import 'core/network/offline_popup.dart';

// 🌐 Global navigator key (IMPORTANT)
final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();

StreamSubscription<ConnectivityResult>? _connectivitySub;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ GLOBAL FLUTTER ERROR HANDLER
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exception}');
  };

  runZonedGuarded(() async {
    // 🔥 Firebase Init
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 🟢 Supabase Init
    await Supabase.initialize(
      url: 'https://tetuisjojxtcisetezfd.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRldHVpc2pvanh0Y2lzZXRlemZkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY3MzIwMjIsImV4cCI6MjA4MjMwODAyMn0.3Ydqvo6ejLYWA8hov75RbpcWMQD58FDg8wViOhLnBEs',
    );

StreamSubscription<List<ConnectivityResult>>? connectivitySub;

// ...

connectivitySub =
    Connectivity().onConnectivityChanged.listen((results) {
  if (results.contains(ConnectivityResult.none)) {
    final context = navigatorKey.currentContext;
    if (context != null) {
      OfflinePopup.show(context);
    }
  }
});

    runApp(const MyApp());
  }, (error, stackTrace) {
    debugPrint('Zone error: $error');
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLanguage.localeNotifier,
      builder: (context, locale, _) {
        return MaterialApp(
          navigatorKey: navigatorKey, // ✅ REQUIRED
          debugShowCheckedModeBanner: false,
          title: 'AgroTrade',

          // 🌍 Localization
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates:
              AppLocalizations.localizationsDelegates,

          theme: ThemeData(
            colorScheme:
                ColorScheme.fromSeed(seedColor: Colors.green),
            useMaterial3: true,
            fontFamily: 'Roboto',
          ),

          // 🚀 Entry Point
          home: const AuthWrapper(),
        );
      },
    );
  }
}
