import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:url_launcher/url_launcher.dart';
import 'athkar_service.dart';
import 'storage_service.dart';

/// Callback type for notification tap handling
typedef NotificationTapCallback = void Function(String? payload);

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final AthkarService _athkarService = AthkarService();

  // Ehsan Platform URLs
  static const String ehsanDeepLink = 'ehsan://'; // Deep link (if available)
  static const String ehsanWebUrl = 'https://ehsan.sa';
  static const String ehsanAppStore =
      'https://apps.apple.com/sa/app/ehsan/id1527455934';

  // Notification payloads
  static const String payloadOpenEhsan = 'open_ehsan';
  static const String payloadLogSadaqah = 'log_sadaqah';

  // Gentle, motivational messages for Sadaqah (not commanding)
  static const List<String> _sadaqahMessages = [
    'صدقة اليوم تفتح أبواب الرزق 🌿',
    'تصدق ولو بالقليل، فالقليل عند الله كثير 💚',
    'الصدقة تطفئ غضب الرب وتدفع ميتة السوء 🤲',
    'داوِم على الصدقة ولو بريال واحد 🌱',
    'الصدقة ظل المؤمن يوم القيامة ☀️',
    'ما نقص مال من صدقة 💰',
    'صدقة السر تطفئ غضب الرب 🌙',
    'اجعل يومك أجمل بصدقة صغيرة 🌸',
  ];

  // Callback for handling notification taps
  NotificationTapCallback? _onNotificationTap;

  /// Set callback for notification tap handling
  void setNotificationTapCallback(NotificationTapCallback callback) {
    _onNotificationTap = callback;
  }

  Future<void> initialize() async {
    tz.initializeTimeZones();

    // Set local timezone (important for iOS scheduled notifications)
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Riyadh'));
    } catch (_) {}

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings with action categories
    final iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      notificationCategories: [
        DarwinNotificationCategory(
          'sadaqah_reminder',
          actions: [
            DarwinNotificationAction.plain(
              'donate',
              'Donate on Ehsan',
              options: {DarwinNotificationActionOption.foreground},
            ),
            DarwinNotificationAction.plain(
              'logged',
              'I gave Sadaqah ✓',
              options: {DarwinNotificationActionOption.foreground},
            ),
          ],
        ),
      ],
    );

    final settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse:
          _onBackgroundNotificationResponse,
    );
  }

  /// Handle notification tap/action
  void _onNotificationResponse(NotificationResponse response) {
    final payload = response.payload;
    final actionId = response.actionId;

    if (actionId == 'donate' || payload == payloadOpenEhsan) {
      openEhsan();
    } else if (actionId == 'logged' || payload == payloadLogSadaqah) {
      _onNotificationTap?.call(payloadLogSadaqah);
    } else {
      // Default tap - open Ehsan
      openEhsan();
    }
  }

  /// Background notification response handler
  @pragma('vm:entry-point')
  static void _onBackgroundNotificationResponse(NotificationResponse response) {
    // Handle in background - will open app
  }

  Future<bool> requestPermissions() async {
    final iOS = await _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    final android = await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    return iOS ?? android ?? false;
  }

  /// Open Ehsan platform - tries deep link first, then web
  Future<void> openEhsan() async {
    // Try deep link first
    final deepLinkUri = Uri.parse(ehsanDeepLink);
    if (await canLaunchUrl(deepLinkUri)) {
      await launchUrl(deepLinkUri);
      return;
    }

    // Fallback to web URL
    final webUri = Uri.parse(ehsanWebUrl);
    if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  /// Open Ehsan in App Store
  Future<void> openEhsanAppStore() async {
    final uri = Uri.parse(ehsanAppStore);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Schedule daily Sadaqah reminder with personalized greeting
  Future<void> scheduleDailySadaqahReminder({
    required int hour,
    required int minute,
  }) async {
    // Cancel only the sadaqah reminder (ID 0), preserve athkar notifications
    await _notifications.cancel(0);

    final scheduledDate = _nextInstanceOfTime(hour, minute);

    // Get user name for personalized greeting
    final storage = StorageService();
    final userName = storage.getUserName();
    final greeting = userName != null && userName.isNotEmpty
        ? 'مرحباً $userName '
        : 'تذكير بالصدقة 💚';

    // Sadaqah-specific message (NOT athkar)
    final message = _getRandomSadaqahMessage();

    await _notifications.zonedSchedule(
      0, // Sadaqah reminder ID
      greeting,
      message,
      scheduledDate,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'sadaqah_reminder_channel',
          'Sadaqah Reminders',
          channelDescription: 'Daily reminders to give Sadaqah',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(message),
          actions: [
            const AndroidNotificationAction(
              'donate',
              'Donate on Ehsan',
              showsUserInterface: true,
            ),
            const AndroidNotificationAction(
              'logged',
              'I gave Sadaqah ✓',
              showsUserInterface: true,
            ),
          ],
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          categoryIdentifier: 'sadaqah_reminder',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents:
          DateTimeComponents.time, // Daily at the same time
      payload: payloadOpenEhsan,
    );
  }

  /// جدولة إشعارات كل 6 ساعات بالأذكار
  Future<void> scheduleAthkarReminders() async {
    // Cancel only athkar notifications (IDs 100-103), preserve sadaqah reminder
    for (int i = 0; i < 4; i++) {
      await _notifications.cancel(i + 100);
    }

    await _athkarService.loadAthkar();

    // جدولة 4 إشعارات يومياً (كل 6 ساعات)
    // الأوقات: 6 صباحاً، 12 ظهراً، 6 مساءً، 12 منتصف الليل
    final List<int> hours = [6, 12, 18, 0];

    for (int i = 0; i < hours.length; i++) {
      final scheduledDate = _nextInstanceOfTime(hours[i], 0);

      // الحصول على ذكر مناسب حسب الوقت
      String title;
      final athkar = _getAthkarForTime(hours[i]);
      final message = athkar?.content ?? 'سبحان الله وبحمده، سبحان الله العظيم';

      if (hours[i] >= 5 && hours[i] < 12) {
        title = 'أذكار الصباح ';
      } else if (hours[i] >= 12 && hours[i] < 17) {
        title = 'تذكير بالأذكار ';
      } else if (hours[i] >= 17 && hours[i] < 21) {
        title = 'أذكار المساء ';
      } else {
        title = 'تذكير بالأذكار ';
      }

      await _notifications.zonedSchedule(
        i + 100, // IDs مختلفة لكل إشعار
        title,
        message,
        scheduledDate,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'athkar_channel',
            'Athkar Reminders',
            channelDescription: 'تذكير بالأذكار كل 6 ساعات',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            styleInformation: BigTextStyleInformation(message),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'athkar_reminder',
      );
    }
  }

  /// الحصول على ذكر مناسب حسب الوقت
  dynamic _getAthkarForTime(int hour) {
    if (hour >= 5 && hour < 12) {
      return _athkarService.getMorningAthkar();
    } else if (hour >= 17 && hour < 21) {
      return _athkarService.getEveningAthkar();
    } else {
      return _athkarService.getRandomNotificationAthkar();
    }
  }

  /// الحصول على الوقت التالي لساعة معينة
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Add a small buffer to ensure the time is definitely in the future
    // This helps with iOS which requires strictly future times
    if (scheduledDate.isBefore(now.add(const Duration(seconds: 30)))) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  String _getRandomSadaqahMessage() {
    final index = DateTime.now().millisecond % _sadaqahMessages.length;
    return _sadaqahMessages[index];
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Show notification with random Athkar
  Future<void> showDynamicNotification() async {
    await _athkarService.loadAthkar();

    String title = 'تذكير بالأذكار 📿';
    String body = 'سبحان الله وبحمده، سبحان الله العظيم';

    try {
      final athkar = _athkarService.getRandomNotificationAthkar();
      if (athkar != null) {
        title = athkar.category;
        body = athkar.content;

        if (athkar.description.isNotEmpty) {
          body = '${athkar.content}\n\n✨ ${athkar.description}';
        }
      }
    } catch (_) {}

    await _notifications.show(
      999,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'athkar_channel',
          'Athkar Reminders',
          channelDescription: 'تذكير بالأذكار',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: 'athkar_reminder',
    );
  }
}
