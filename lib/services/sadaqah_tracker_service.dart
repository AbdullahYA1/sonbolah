import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sadaqah_record.dart';

/// Service for tracking Sadaqah donations and calculating streaks
/// All data stored locally - privacy-friendly, no amounts tracked
class SadaqahTrackerService {
  static final SadaqahTrackerService _instance =
      SadaqahTrackerService._internal();
  factory SadaqahTrackerService() => _instance;
  SadaqahTrackerService._internal();

  static const String _keyRecords = 'sadaqah_records';
  static const String _keyBestStreak = 'best_streak';

  SharedPreferences? _prefs;
  List<SadaqahRecord> _records = [];

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadRecords();
  }

  Future<void> _loadRecords() async {
    final jsonString = _prefs?.getString(_keyRecords);
    if (jsonString != null) {
      final List<dynamic> jsonList = json.decode(jsonString);
      _records = jsonList.map((json) => SadaqahRecord.fromJson(json)).toList();
      // Sort by date descending
      _records.sort((a, b) => b.date.compareTo(a.date));
    }
  }

  Future<void> _saveRecords() async {
    final jsonList = _records.map((r) => r.toJson()).toList();
    await _prefs?.setString(_keyRecords, json.encode(jsonList));
  }

  /// Log a new sadaqah/zakah - this is the "I gave sadaqah" action
  Future<SadaqahRecord> logSadaqah({
    required SadaqahType type,
    String? note,
    DateTime? date,
  }) async {
    final record = SadaqahRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: date ?? DateTime.now(),
      type: type,
      note: note,
    );

    _records.insert(0, record);
    await _saveRecords();

    // Update best streak if needed
    final stats = getStats();
    final currentBest = _prefs?.getInt(_keyBestStreak) ?? 0;
    if (stats.currentStreak > currentBest) {
      await _prefs?.setInt(_keyBestStreak, stats.currentStreak);
    }

    return record;
  }

  /// Delete a record
  Future<void> deleteRecord(String id) async {
    _records.removeWhere((r) => r.id == id);
    await _saveRecords();
  }

  /// Get all records
  List<SadaqahRecord> getAllRecords() => List.unmodifiable(_records);

  /// Get records for today
  List<SadaqahRecord> getTodayRecords() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    return _records
        .where((r) =>
            r.date.isAfter(today.subtract(const Duration(seconds: 1))) &&
            r.date.isBefore(tomorrow))
        .toList();
  }

  /// Get records for current week (kept for compatibility)
  List<SadaqahRecord> getThisWeekRecords() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    final weekStart =
        DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);

    return _records.where((r) => r.date.isAfter(weekStart)).toList();
  }

  /// Get the last donation date
  DateTime? getLastDonationDate() {
    if (_records.isEmpty) return null;
    return _records.first.date;
  }

  /// Calculate current streak (consecutive days with at least 1 sadaqah)
  int calculateCurrentStreak() {
    if (_records.isEmpty) return 0;

    final now = DateTime.now();
    int streak = 0;

    // Get today's date (start of day)
    DateTime currentDay = DateTime(now.year, now.month, now.day);

    // Check if there's a donation today
    bool hasToday = _hasRecordOnDay(currentDay);

    if (!hasToday) {
      // Check if last donation was yesterday (streak might still be alive)
      final yesterday = currentDay.subtract(const Duration(days: 1));
      if (!_hasRecordOnDay(yesterday)) {
        return 0; // No donation yesterday either, streak is broken
      }
      // Start counting from yesterday
      currentDay = yesterday;
    }

    // Count consecutive days backwards
    while (_hasRecordOnDay(currentDay)) {
      streak++;
      currentDay = currentDay.subtract(const Duration(days: 1));
    }

    return streak;
  }

  /// Check if there's at least one record on the given day
  bool _hasRecordOnDay(DateTime dayStart) {
    final dayEnd = dayStart.add(const Duration(days: 1));
    return _records.any((r) =>
        r.date.isAfter(dayStart.subtract(const Duration(seconds: 1))) &&
        r.date.isBefore(dayEnd));
  }

  /// Get best streak ever
  int getBestStreak() {
    final storedBest = _prefs?.getInt(_keyBestStreak) ?? 0;
    final current = calculateCurrentStreak();
    return current > storedBest ? current : storedBest;
  }

  /// Get comprehensive stats
  StreakStats getStats() {
    final todayRecords = getTodayRecords();
    final currentStreak = calculateCurrentStreak();
    final bestStreak = getBestStreak();

    return StreakStats(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      thisWeekCount: todayRecords.length, // Now represents today's count
      totalCount: _records.length,
      lastDonationDate: getLastDonationDate(),
    );
  }

  /// Get records grouped by day for history view
  Map<String, List<SadaqahRecord>> getRecordsGroupedByDay() {
    final Map<String, List<SadaqahRecord>> grouped = {};

    for (final record in _records) {
      final dayStart =
          DateTime(record.date.year, record.date.month, record.date.day);
      final key =
          '${dayStart.year}-${dayStart.month.toString().padLeft(2, '0')}-${dayStart.day.toString().padLeft(2, '0')}';

      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(record);
    }

    return grouped;
  }

  /// Get counts by type
  Map<SadaqahType, int> getCountsByType() {
    int sadaqahCount = 0;
    int zakahCount = 0;

    for (final record in _records) {
      if (record.type == SadaqahType.sadaqah) {
        sadaqahCount++;
      } else {
        zakahCount++;
      }
    }

    return {
      SadaqahType.sadaqah: sadaqahCount,
      SadaqahType.zakah: zakahCount,
    };
  }
}
