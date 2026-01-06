/// نموذج ذكر من الأذكار
class Athkar {
  final String content;
  final String category;
  final String count;
  final String description;
  final String reference;

  Athkar({
    required this.content,
    required this.category,
    required this.count,
    this.description = '',
    this.reference = '',
  });

  /// إنشاء من JSON
  factory Athkar.fromJson(Map<String, dynamic> json) {
    return Athkar(
      content: json['content'] ?? '',
      category: json['category'] ?? '',
      count: json['count']?.toString() ?? '1',
      description: json['description'] ?? '',
      reference: json['reference'] ?? '',
    );
  }

  /// تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'category': category,
      'count': count,
      'description': description,
      'reference': reference,
    };
  }

  /// الحصول على نص الذكر مع الفضل (إن وجد)
  String get fullText {
    if (description.isNotEmpty) {
      return '$content\n\n📿 $description';
    }
    return content;
  }

  /// الحصول على نص مختصر للإشعارات
  String get notificationText {
    // إذا كان النص طويلاً، نأخذ أول 200 حرف
    if (content.length > 200) {
      return '${content.substring(0, 200)}...';
    }
    return content;
  }

  /// هل الذكر قصير بما يكفي للإشعار؟
  bool get isSuitableForNotification => content.length <= 250;
}
