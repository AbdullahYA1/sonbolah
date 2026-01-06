// ═══════════════════════════════════════════════════════════════════════════════
// سنبلة - Sunbula
// تطبيق للتذكير بالصدقة والزكاة | Sadaqah & Zakat Reminder App
//
// Copyright © 2026 Abdullah Alowais. All rights reserved.
// جميع الحقوق محفوظة © 2026 عبدالله العويس
//
// This software is proprietary and confidential.
// Unauthorized copying, distribution, or modification is strictly prohibited.
// ═══════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/landing_screen.dart';
import 'screens/sadaqah_tracker_screen.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'services/sadaqah_tracker_service.dart';
import 'models/sadaqah_record.dart';
import 'l10n/app_localizations.dart';
import 'l10n/locale_provider.dart';

// Global navigator key for notification navigation
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await StorageService().initialize();
  await NotificationService().initialize();
  await NotificationService().requestPermissions();

  // Schedule athkar reminders every 6 hours (always enabled)
  await NotificationService().scheduleAthkarReminders();

  // Initialize tracker service
  await SadaqahTrackerService().initialize();

  // Load saved locale
  await LocaleProvider().loadSavedLocale();

  // Set up notification action handler
  NotificationService().setNotificationTapCallback(_handleNotificationAction);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SadaqahReminderApp());
}

// Handle notification action callbacks
void _handleNotificationAction(String? payload) async {
  if (payload == null) return;

  if (payload == 'log_sadaqah') {
    // Log the sadaqah automatically
    final tracker = SadaqahTrackerService();
    await tracker.initialize();
    await tracker.logSadaqah(type: SadaqahType.sadaqah);

    // Navigate to tracker screen
    navigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => const SadaqahTrackerScreen()),
    );
  } else if (payload == 'open_ehsan') {
    // Open Ehsan app/website
    await NotificationService().openEhsan();
  }
}

class SadaqahReminderApp extends StatefulWidget {
  const SadaqahReminderApp({super.key});

  @override
  State<SadaqahReminderApp> createState() => _SadaqahReminderAppState();
}

class _SadaqahReminderAppState extends State<SadaqahReminderApp> {
  final LocaleProvider _localeProvider = LocaleProvider();

  @override
  void initState() {
    super.initState();
    _localeProvider.addListener(_onLocaleChange);
  }

  @override
  void dispose() {
    _localeProvider.removeListener(_onLocaleChange);
    super.dispose();
  }

  void _onLocaleChange() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sadaqah Reminder',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,

      // Localization
      locale: _localeProvider.locale,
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

      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'SF Pro Display',
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B4B5A),
          primary: const Color(0xFF1B4B5A),
        ),
      ),

      // Set text direction based on locale
      builder: (context, child) {
        return Directionality(
          textDirection:
              _localeProvider.isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },

      home: const LandingScreen(),
    );
  }
}
