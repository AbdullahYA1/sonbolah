/// Model for tracking Sadaqah/Zakah donations (count only, no amounts)
class SadaqahRecord {
  final String id;
  final DateTime date;
  final SadaqahType type;
  final String? note;

  SadaqahRecord({
    required this.id,
    required this.date,
    required this.type,
    this.note,
  });

  factory SadaqahRecord.fromJson(Map<String, dynamic> json) {
    return SadaqahRecord(
      id: json['id'] ?? '',
      date: DateTime.parse(json['date']),
      type: json['type'] == 'zakah' ? SadaqahType.zakah : SadaqahType.sadaqah,
      note: json['note'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'type': type == SadaqahType.zakah ? 'zakah' : 'sadaqah',
      'note': note,
    };
  }
}

enum SadaqahType { sadaqah, zakah }

/// Model for streak statistics
class StreakStats {
  final int currentStreak;
  final int bestStreak;
  final int thisWeekCount;
  final int totalCount;
  final DateTime? lastDonationDate;

  StreakStats({
    required this.currentStreak,
    required this.bestStreak,
    required this.thisWeekCount,
    required this.totalCount,
    this.lastDonationDate,
  });

  factory StreakStats.empty() {
    return StreakStats(
      currentStreak: 0,
      bestStreak: 0,
      thisWeekCount: 0,
      totalCount: 0,
      lastDonationDate: null,
    );
  }

  factory StreakStats.fromJson(Map<String, dynamic> json) {
    return StreakStats(
      currentStreak: json['current_streak'] ?? 0,
      bestStreak: json['best_streak'] ?? 0,
      thisWeekCount: json['this_week_count'] ?? 0,
      totalCount: json['total_count'] ?? 0,
      lastDonationDate: json['last_donation_date'] != null
          ? DateTime.parse(json['last_donation_date'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_streak': currentStreak,
      'best_streak': bestStreak,
      'this_week_count': thisWeekCount,
      'total_count': totalCount,
      'last_donation_date': lastDonationDate?.toIso8601String(),
    };
  }
}
