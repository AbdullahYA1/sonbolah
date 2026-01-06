import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../models/sadaqah_record.dart';
import '../services/sadaqah_tracker_service.dart';
import '../services/notification_service.dart';
import '../l10n/app_localizations.dart';

class SadaqahTrackerScreen extends StatefulWidget {
  const SadaqahTrackerScreen({super.key});

  @override
  State<SadaqahTrackerScreen> createState() => _SadaqahTrackerScreenState();
}

class _SadaqahTrackerScreenState extends State<SadaqahTrackerScreen> {
  final SadaqahTrackerService _tracker = SadaqahTrackerService();
  StreakStats _stats = StreakStats.empty();
  List<SadaqahRecord> _recentRecords = [];
  bool _isLoading = true;

  // Helper to check if current locale is Arabic
  bool get _isArabic => AppLocalizations.of(context)?.isArabic ?? true;

  // Localized string helper
  String _tr(String arText, String enText) => _isArabic ? arText : enText;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _tracker.initialize();
    setState(() {
      _stats = _tracker.getStats();
      _recentRecords = _tracker.getAllRecords().take(10).toList();
      _isLoading = false;
    });
  }

  Future<void> _logSadaqah(SadaqahType type) async {
    await _tracker.logSadaqah(type: type);
    await _loadData();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            type == SadaqahType.sadaqah
                ? _tr('تم تسجيل الصدقة! تقبّل الله منك 🤲',
                    'Sadaqah logged! May Allah accept it 🤲')
                : _tr('تم تسجيل الزكاة! تقبّل الله منك 🤲',
                    'Zakah logged! May Allah accept it 🤲'),
          ),
          backgroundColor: const Color(0xFF1B4B5A),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _showLogDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _tr('تصدّقت بـ...', 'I gave...'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _LogOptionButton(
                    title: _tr('صدقة', 'Sadaqah'),
                    subtitle: _tr('تبرع تطوعي', 'Voluntary charity'),
                    icon: Icons.favorite_outline,
                    color: const Color(0xFF1B4B5A),
                    onTap: () {
                      Navigator.pop(context);
                      _logSadaqah(SadaqahType.sadaqah);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _LogOptionButton(
                    title: _tr('زكاة', 'Zakah'),
                    subtitle: _tr('فريضة واجبة', 'Obligatory charity'),
                    icon: Icons.account_balance_outlined,
                    color: const Color(0xFF2D6A7A),
                    onTap: () {
                      Navigator.pop(context);
                      _logSadaqah(SadaqahType.zakah);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                _tr('إلغاء', 'Cancel'),
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CupertinoActivityIndicator())
            : CustomScrollView(
                slivers: [
                  // Header
                  SliverToBoxAdapter(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(8, 8, 16, 24),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF1B4B5A),
                            Color(0xFF2D6A7A),
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: const Icon(
                                  Icons.arrow_back_ios,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  _tr('سجل الصدقات', 'Sadaqah Tracker'),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    NotificationService().openEhsan(),
                                icon: const Icon(
                                  Icons.open_in_new,
                                  color: Colors.white,
                                  size: 22,
                                ),
                                tooltip: _tr('فتح إحسان', 'Open Ehsan'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Stats Cards
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Streak Card
                          _StreakCard(stats: _stats, isArabic: _isArabic),
                          const SizedBox(height: 16),

                          // Quick Stats Row
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  title: _tr('اليوم', 'Today'),
                                  value: _stats.thisWeekCount.toString(),
                                  icon: Icons.today,
                                  color: const Color(0xFF1B4B5A),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  title: _tr('المجموع', 'Total'),
                                  value: _stats.totalCount.toString(),
                                  icon: Icons.favorite,
                                  color: const Color(0xFF2D6A7A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Log Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _showLogDialog,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1B4B5A),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_circle_outline,
                                      size: 22),
                                  const SizedBox(width: 10),
                                  Text(
                                    _tr('سجّل صدقتك', 'Log Sadaqah'),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Recent Activity Header
                  if (_recentRecords.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                        child: Text(
                          _tr('النشاط الأخير', 'Recent Activity'),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),

                  // Recent Records List
                  if (_recentRecords.isNotEmpty)
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final record = _recentRecords[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 4,
                            ),
                            child: _RecordTile(
                              record: record,
                              onDelete: () async {
                                await _tracker.deleteRecord(record.id);
                                await _loadData();
                              },
                              isArabic: _isArabic,
                            ),
                          );
                        },
                        childCount: _recentRecords.length,
                      ),
                    ),

                  // Empty State
                  if (_recentRecords.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          children: [
                            Icon(
                              Icons.favorite_border,
                              size: 64,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _tr('لم تسجّل أي تبرعات بعد',
                                  'No donations logged yet'),
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[500],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _tr('اضغط "سجّل صدقتك" للبدء',
                                  'Tap "Log Sadaqah" to start'),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[400],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SliverToBoxAdapter(child: SizedBox(height: 40)),
                ],
              ),
      ),
    );
  }
}

// Streak Card Widget
class _StreakCard extends StatelessWidget {
  final StreakStats stats;
  final bool isArabic;

  const _StreakCard({required this.stats, required this.isArabic});

  String _tr(String ar, String en) => isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B4B5A), Color(0xFF2D6A7A)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B4B5A).withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_fire_department,
                  color: Colors.orange, size: 28),
              const SizedBox(width: 8),
              Text(
                '${stats.currentStreak}',
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _tr('يوم\nمتتالي', 'Day\nStreak'),
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                  height: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events, color: Colors.amber, size: 18),
                const SizedBox(width: 6),
                Text(
                  _tr('الأفضل: ${stats.bestStreak} أيام',
                      'Best: ${stats.bestStreak} days'),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (stats.lastDonationDate != null) ...[
            const SizedBox(height: 12),
            Text(
              _tr('آخر تبرع: ${_formatDate(stats.lastDonationDate!)}',
                  'Last donation: ${_formatDate(stats.lastDonationDate!)}'),
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return _tr('اليوم', 'Today');
    if (diff.inDays == 1) return _tr('أمس', 'Yesterday');
    if (diff.inDays < 7) {
      return _tr('منذ ${diff.inDays} أيام', '${diff.inDays} days ago');
    }
    return '${date.day}/${date.month}/${date.year}';
  }
}

// Stat Card Widget
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

// Log Option Button
class _LogOptionButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _LogOptionButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Record Tile Widget
class _RecordTile extends StatelessWidget {
  final SadaqahRecord record;
  final VoidCallback onDelete;
  final bool isArabic;

  const _RecordTile({
    required this.record,
    required this.onDelete,
    required this.isArabic,
  });

  String _tr(String ar, String en) => isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    final isSadaqah = record.type == SadaqahType.sadaqah;

    return Dismissible(
      key: Key(record.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red[400],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSadaqah
                    ? const Color(0xFF1B4B5A).withValues(alpha: 0.1)
                    : const Color(0xFF2D6A7A).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isSadaqah ? Icons.favorite : Icons.account_balance,
                color: isSadaqah
                    ? const Color(0xFF1B4B5A)
                    : const Color(0xFF2D6A7A),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isSadaqah ? _tr('صدقة', 'Sadaqah') : _tr('زكاة', 'Zakah'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatDateTime(record.date),
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.check_circle,
              color: Colors.green[400],
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    String timeStr =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    if (diff.inDays == 0) return _tr('اليوم $timeStr', 'Today $timeStr');
    if (diff.inDays == 1) return _tr('أمس $timeStr', 'Yesterday $timeStr');
    return '${date.day}/${date.month}/${date.year}';
  }
}
