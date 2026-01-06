import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // App
      'appTitle': 'Sadaqah Reminder',

      // Home Screen
      'headerGreeting': 'Sadaqah Reminder',
      'headerSubtitle': 'Weekly reminder for charity',

      // Weekly Reminder Card
      'weeklyReminder': 'Weekly Reminder',
      'everyWeek': 'Every',
      'at': 'at',
      'disabled': 'Disabled',

      // Athkar Reminder Card
      'athkarReminder': 'Athkar Reminder',
      'every6Hours': 'Every 6 hours',

      // Streak Card
      'givingStreak': 'Giving Streak',
      'week': 'week',
      'weeks': 'weeks',
      'thisWeek': 'This week',
      'logSadaqah': 'Log your Sadaqah',

      // Buttons
      'editReminder': 'Edit Reminder',
      'previewNotification': 'Preview Notification',
      'donateViaEhsan': 'Donate via Ehsan',

      // Quote
      'quote': '"Charity does not decrease wealth"',
      'quoteAuthor': '— Prophet Muhammad',

      // Days
      'monday': 'Monday',
      'tuesday': 'Tuesday',
      'wednesday': 'Wednesday',
      'thursday': 'Thursday',
      'friday': 'Friday',
      'saturday': 'Saturday',
      'sunday': 'Sunday',

      // Edit Reminder Screen
      'editReminderTitle': 'Edit Reminder',
      'selectDay': 'Select Day',
      'selectTime': 'Select Time',
      'enableReminder': 'Enable Reminder',
      'save': 'Save',
      'cancel': 'Cancel',

      // Notification Preview Screen
      'notificationPreview': 'Notification Preview',
      'previewDescription': 'This is how your reminder will look',
      'now': 'Now',
      'testNotification': 'Test Notification',
      'sendTestNotification': 'Send Test Notification',

      // Sadaqah Tracker Screen
      'sadaqahTracker': 'Sadaqah Tracker',
      'totalSadaqah': 'Total Sadaqah',
      'currentStreak': 'Current Streak',
      'bestStreak': 'Best Streak',
      'addSadaqah': 'Add Sadaqah',
      'history': 'History',
      'noRecords': 'No records yet',
      'startGiving': 'Start your giving journey!',

      // Settings
      'settings': 'Settings',
      'language': 'Language',
      'arabic': 'Arabic',
      'english': 'English',

      // Notifications
      'reminderTitle': 'Sadaqah Reminder 💝',
      'athkarTitle': 'Athkar Reminder 📿',
      'morningAthkar': '🌅 Morning Athkar',
      'eveningAthkar': '🌆 Evening Athkar',
      'nightAthkar': '🌙 Athkar Reminder',

      // Time periods
      'am': 'AM',
      'pm': 'PM',
    },
    'ar': {
      // App
      'appTitle': 'تذكير الصدقة',

      // Home Screen
      'headerGreeting': 'تذكير الصدقة',
      'headerSubtitle': 'تذكير أسبوعي بالصدقة',

      // Weekly Reminder Card
      'weeklyReminder': 'التذكير الأسبوعي',
      'everyWeek': 'كل',
      'at': 'الساعة',
      'disabled': 'معطّل',

      // Athkar Reminder Card
      'athkarReminder': 'تذكير الأذكار',
      'every6Hours': 'كل ٦ ساعات',

      // Streak Card
      'givingStreak': 'سلسلة العطاء',
      'week': 'أسبوع',
      'weeks': 'أسابيع',
      'thisWeek': 'هذا الأسبوع',
      'logSadaqah': 'سجّل صدقتك',

      // Buttons
      'editReminder': 'تعديل التذكير',
      'previewNotification': 'معاينة الإشعار',
      'donateViaEhsan': 'تبرع عبر إحسان',

      // Quote
      'quote': '"ما نقصت صدقة من مال"',
      'quoteAuthor': '— النبي محمد',

      // Days
      'monday': 'الإثنين',
      'tuesday': 'الثلاثاء',
      'wednesday': 'الأربعاء',
      'thursday': 'الخميس',
      'friday': 'الجمعة',
      'saturday': 'السبت',
      'sunday': 'الأحد',

      // Edit Reminder Screen
      'editReminderTitle': 'تعديل التذكير',
      'selectDay': 'اختر اليوم',
      'selectTime': 'اختر الوقت',
      'enableReminder': 'تفعيل التذكير',
      'save': 'حفظ',
      'cancel': 'إلغاء',

      // Notification Preview Screen
      'notificationPreview': 'معاينة الإشعار',
      'previewDescription': 'هكذا سيظهر تذكيرك',
      'now': 'الآن',
      'testNotification': 'اختبار الإشعار',
      'sendTestNotification': 'إرسال إشعار تجريبي',

      // Sadaqah Tracker Screen
      'sadaqahTracker': 'متتبع الصدقات',
      'totalSadaqah': 'إجمالي الصدقات',
      'currentStreak': 'السلسلة الحالية',
      'bestStreak': 'أفضل سلسلة',
      'addSadaqah': 'إضافة صدقة',
      'history': 'السجل',
      'noRecords': 'لا توجد سجلات بعد',
      'startGiving': 'ابدأ رحلة العطاء!',

      // Settings
      'settings': 'الإعدادات',
      'language': 'اللغة',
      'arabic': 'العربية',
      'english': 'الإنجليزية',

      // Notifications
      'reminderTitle': 'تذكير الصدقة 💝',
      'athkarTitle': 'تذكير بالأذكار 📿',
      'morningAthkar': '🌅 أذكار الصباح',
      'eveningAthkar': '🌆 أذكار المساء',
      'nightAthkar': '🌙 تذكير بالأذكار',

      // Time periods
      'am': 'ص',
      'pm': 'م',
    },
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  // Convenience getters
  String get appTitle => get('appTitle');
  String get headerGreeting => get('headerGreeting');
  String get headerSubtitle => get('headerSubtitle');
  String get weeklyReminder => get('weeklyReminder');
  String get everyWeek => get('everyWeek');
  String get at => get('at');
  String get disabled => get('disabled');
  String get athkarReminder => get('athkarReminder');
  String get every6Hours => get('every6Hours');
  String get givingStreak => get('givingStreak');
  String get week => get('week');
  String get weeks => get('weeks');
  String get thisWeek => get('thisWeek');
  String get logSadaqah => get('logSadaqah');
  String get editReminder => get('editReminder');
  String get previewNotification => get('previewNotification');
  String get donateViaEhsan => get('donateViaEhsan');
  String get quote => get('quote');
  String get quoteAuthor => get('quoteAuthor');
  String get monday => get('monday');
  String get tuesday => get('tuesday');
  String get wednesday => get('wednesday');
  String get thursday => get('thursday');
  String get friday => get('friday');
  String get saturday => get('saturday');
  String get sunday => get('sunday');
  String get editReminderTitle => get('editReminderTitle');
  String get selectDay => get('selectDay');
  String get selectTime => get('selectTime');
  String get enableReminder => get('enableReminder');
  String get save => get('save');
  String get cancel => get('cancel');
  String get notificationPreview => get('notificationPreview');
  String get previewDescription => get('previewDescription');
  String get now => get('now');
  String get testNotification => get('testNotification');
  String get sendTestNotification => get('sendTestNotification');
  String get sadaqahTracker => get('sadaqahTracker');
  String get totalSadaqah => get('totalSadaqah');
  String get currentStreak => get('currentStreak');
  String get bestStreak => get('bestStreak');
  String get addSadaqah => get('addSadaqah');
  String get history => get('history');
  String get noRecords => get('noRecords');
  String get startGiving => get('startGiving');
  String get settings => get('settings');
  String get language => get('language');
  String get arabic => get('arabic');
  String get english => get('english');
  String get reminderTitle => get('reminderTitle');
  String get athkarTitle => get('athkarTitle');
  String get morningAthkar => get('morningAthkar');
  String get eveningAthkar => get('eveningAthkar');
  String get nightAthkar => get('nightAthkar');
  String get am => get('am');
  String get pm => get('pm');

  // Helper method to get day name
  String getDayName(String dayKey) {
    switch (dayKey) {
      case 'الإثنين':
      case 'Monday':
        return monday;
      case 'الثلاثاء':
      case 'Tuesday':
        return tuesday;
      case 'الأربعاء':
      case 'Wednesday':
        return wednesday;
      case 'الخميس':
      case 'Thursday':
        return thursday;
      case 'الجمعة':
      case 'Friday':
        return friday;
      case 'السبت':
      case 'Saturday':
        return saturday;
      case 'الأحد':
      case 'Sunday':
        return sunday;
      default:
        return dayKey;
    }
  }

  bool get isArabic => locale.languageCode == 'ar';
  bool get isEnglish => locale.languageCode == 'en';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
