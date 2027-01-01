import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/supabase_config.dart';
import 'core/localization/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'screens/main_shell_screen.dart';
import 'state/app_state.dart';
import 'state/cart_state.dart';
import 'state/catalog_state.dart';
import 'state/occasion_state.dart';
import 'state/order_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
  } catch (e) {
    debugPrint('Supabase initialize info: $e');
  }

  // Set immersive status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF060608),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => CartState()),
        ChangeNotifierProvider(create: (_) => CatalogState()),
        ChangeNotifierProvider(create: (_) => OrderState()),
        ChangeNotifierProvider(
          create: (_) => OccasionState()..load(),
        ),
      ],
      child: const MahaPharmacyApp(),
    ),
  );
}

class MahaPharmacyApp extends StatelessWidget {
  const MahaPharmacyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return MaterialApp(
      title: 'صيدلية د. مها سليمان',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(appState.locale.languageCode),
      darkTheme: AppTheme.darkTheme(appState.locale.languageCode),
      themeMode: appState.themeMode, // System-based Dark/Light mode matching phone settings
      locale: appState.locale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const MainShellScreen(),
    );
  }
}

