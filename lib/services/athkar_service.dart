import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../models/athkar_model.dart';

/// خدمة إدارة الأذكار
class AthkarService {
  static final AthkarService _instance = AthkarService._internal();
  factory AthkarService() => _instance;
  AthkarService._internal();

  List<Athkar> _allAthkar = [];
  List<Athkar> _notificationAthkar = []; // أذكار مناسبة للإشعارات
  bool _isLoaded = false;
  final Random _random = Random();

  /// تحميل الأذكار من ملف JSON
  Future<void> loadAthkar() async {
    if (_isLoaded) return;

    try {
      final String jsonString =
          await rootBundle.loadString('assets/athkar.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      _allAthkar = [];

      // استخراج الأذكار من جميع الفئات
      jsonData.forEach((category, athkarList) {
        if (athkarList is List) {
          for (final item in athkarList) {
            if (item is Map<String, dynamic>) {
              final athkar = Athkar.fromJson(item);
              _allAthkar.add(athkar);
            }
          }
        }
      });

      // فلترة الأذكار المناسبة للإشعارات (القصيرة والمتوسطة)
      _notificationAthkar =
          _allAthkar.where((a) => a.isSuitableForNotification).toList();

      _isLoaded = true;
      debugPrint('✅ تم تحميل ${_allAthkar.length} ذكر');
      debugPrint('📱 ${_notificationAthkar.length} ذكر مناسب للإشعارات');
    } catch (e) {
      debugPrint('❌ خطأ في تحميل الأذكار: $e');
      _isLoaded = false;
    }
  }

  /// الحصول على ذكر عشوائي
  Athkar? getRandomAthkar() {
    if (_allAthkar.isEmpty) return null;
    return _allAthkar[_random.nextInt(_allAthkar.length)];
  }

  /// الحصول على ذكر عشوائي مناسب للإشعارات
  Athkar? getRandomNotificationAthkar() {
    if (_notificationAthkar.isEmpty) return getRandomAthkar();
    return _notificationAthkar[_random.nextInt(_notificationAthkar.length)];
  }

  /// الحصول على أذكار حسب الفئة
  List<Athkar> getAthkarByCategory(String category) {
    return _allAthkar.where((a) => a.category == category).toList();
  }

  /// الحصول على ذكر عشوائي من فئة معينة
  Athkar? getRandomAthkarFromCategory(String category) {
    final categoryAthkar = getAthkarByCategory(category);
    if (categoryAthkar.isEmpty) return null;
    return categoryAthkar[_random.nextInt(categoryAthkar.length)];
  }

  /// الحصول على جميع الفئات
  List<String> getAllCategories() {
    return _allAthkar.map((a) => a.category).toSet().toList();
  }

  /// الحصول على عدد الأذكار
  int get totalCount => _allAthkar.length;

  /// الحصول على عدد الأذكار المناسبة للإشعارات
  int get notificationSuitableCount => _notificationAthkar.length;

  /// هل تم التحميل؟
  bool get isLoaded => _isLoaded;

  /// الحصول على ذكر الصباح عشوائي
  Athkar? getMorningAthkar() {
    return getRandomAthkarFromCategory('أذكار الصباح');
  }

  /// الحصول على ذكر المساء عشوائي
  Athkar? getEveningAthkar() {
    return getRandomAthkarFromCategory('أذكار المساء');
  }

  /// الحصول على تسبيحة عشوائية
  Athkar? getRandomTasbih() {
    return getRandomAthkarFromCategory('تسابيح');
  }

  /// الحصول على ذكر بعد الصلاة عشوائي
  Athkar? getAfterPrayerAthkar() {
    return getRandomAthkarFromCategory('أذكار بعد السلام من الصلاة المفروضة');
  }
}
