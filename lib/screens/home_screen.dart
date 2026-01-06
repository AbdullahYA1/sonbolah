import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../services/sadaqah_tracker_service.dart';
import '../models/sadaqah_record.dart';
import '../l10n/locale_provider.dart';
import 'edit_reminder_screen.dart';
import 'edit_name_screen.dart';
import 'sadaqah_tracker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final StorageService _storage = StorageService();
  final NotificationService _notificationService = NotificationService();
  final SadaqahTrackerService _tracker = SadaqahTrackerService();

  bool _isReminderEnabled = true;
  String _reminderDay = 'الجمعة';
  String _reminderTime = '09:00 م';
  bool _isLoading = true;
  int _currentStreak = 0;
  bool _hasLoggedThisWeek = false;
  int _totalDonations = 0;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Localization helper
  bool get _isArabic => LocaleProvider().isArabic;
  String _tr(String ar, String en) => _isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _loadSettings();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);

    final isEnabled = _storage.isReminderActive();
    final day = _storage.getReminderDay();
    final time = _storage.getReminderTime();

    final stats = _tracker.getStats();

    if (mounted) {
      setState(() {
        _isReminderEnabled = isEnabled;
        _reminderDay = day;
        _reminderTime = time;
        _currentStreak = stats.currentStreak;
        _hasLoggedThisWeek = stats.thisWeekCount > 0;
        _totalDonations = stats.totalCount;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleReminder(bool value) async {
    setState(() => _isReminderEnabled = value);
    await _storage.saveReminderSettings(
      day: _reminderDay,
      time: _reminderTime,
      active: value,
    );

    if (value) {
      // Parse time and schedule daily notification
      final parts = _reminderTime.split(':');
      final hourPart = int.tryParse(parts[0]) ?? 9;
      final isPM = _reminderTime.contains('م') || _reminderTime.contains('PM');
      final hour24 = isPM && hourPart != 12
          ? hourPart + 12
          : (!isPM && hourPart == 12 ? 0 : hourPart);
      final minute = int.tryParse(parts[1].split(' ')[0]) ?? 0;

      await _notificationService.scheduleDailySadaqahReminder(
        hour: hour24,
        minute: minute,
      );
    } else {
      await _notificationService.cancelAllNotifications();
    }
  }

  void _editReminder() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => EditReminderScreen(
          initialDay: _reminderDay,
          initialTime: _reminderTime,
          initialActive: _isReminderEnabled,
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() {
        _isReminderEnabled = result['active'];
        _reminderDay = result['day'];
        _reminderTime = result['time'];
      });

      await _storage.saveReminderSettings(
        day: _reminderDay,
        time: _reminderTime,
        active: _isReminderEnabled,
      );

      if (_isReminderEnabled) {
        // Parse time and schedule daily notification
        final parts = _reminderTime.split(':');
        final hourPart = int.tryParse(parts[0]) ?? 9;
        final isPM =
            _reminderTime.contains('م') || _reminderTime.contains('PM');
        final hour24 = isPM && hourPart != 12
            ? hourPart + 12
            : (!isPM && hourPart == 12 ? 0 : hourPart);
        final minute = int.tryParse(parts[1].split(' ')[0]) ?? 0;

        await _notificationService.scheduleDailySadaqahReminder(
          hour: hour24,
          minute: minute,
        );
      } else {
        await _notificationService.cancelAllNotifications();
      }
    }
  }

  Future<void> _logDonation(SadaqahType type) async {
    await _tracker.logSadaqah(type: type);
    await _loadSettings();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_tr(
            type == SadaqahType.sadaqah
                ? 'تم تسجيل الصدقة! جزاك الله خيراً 🤲'
                : 'تم تسجيل الزكاة! جزاك الله خيراً 🤲',
            type == SadaqahType.sadaqah
                ? 'Sadaqah logged! Jazakallahu Khairan 🤲'
                : 'Zakah logged! Jazakallahu Khairan 🤲',
          )),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1B4B5A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void _showLogDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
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
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _DonationTypeButton(
                    icon: Icons.favorite,
                    title: _tr('صدقة', 'Sadaqah'),
                    subtitle: _tr('تبرع تطوعي', 'Voluntary charity'),
                    color: const Color(0xFF1B4B5A),
                    onTap: () {
                      Navigator.pop(context);
                      _logDonation(SadaqahType.sadaqah);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _DonationTypeButton(
                    icon: Icons.account_balance,
                    title: _tr('زكاة', 'Zakah'),
                    subtitle: _tr('فريضة واجبة', 'Obligatory charity'),
                    color: const Color(0xFF2D6A7A),
                    onTap: () {
                      Navigator.pop(context);
                      _logDonation(SadaqahType.zakah);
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
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _toggleLanguage() {
    LocaleProvider().toggleLanguage();
    setState(() {});
  }

  void _editName() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const EditNameScreen()),
    );

    if (result == true && mounted) {
      // Refresh UI if name was changed
      setState(() {});
    }
  }

  // Get localized time
  String _getLocalizedTime(String arabicTime) {
    if (_isArabic) return arabicTime;

    return arabicTime.replaceAll('ص', 'AM').replaceAll('م', 'PM');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF1B4B5A),
              ),
            )
          : FadeTransition(
              opacity: _fadeAnimation,
              child: SafeArea(
                child: CustomScrollView(
                  slivers: [
                    // Header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                // Sunbula Logo
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1B4B5A)
                                        .withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: CustomPaint(
                                      size: const Size(24, 28),
                                      painter: SunbulaPainter(
                                          color: const Color(0xFF1B4B5A)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _tr('سُنبُلة', 'Sunbula'),
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1A1A1A),
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    Text(
                                      _tr('تذكير يومي للصدقة',
                                          'Daily reminder for charity'),
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            // Header Buttons Row
                            Row(
                              children: [
                                // Edit Name Button
                                GestureDetector(
                                  onTap: _editName,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1B4B5A)
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.person_outline_rounded,
                                      color: Color(0xFF1B4B5A),
                                      size: 22,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Language Toggle Button
                                GestureDetector(
                                  onTap: _toggleLanguage,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1B4B5A)
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      _isArabic ? 'EN' : 'ع',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1B4B5A),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Main Content
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          // Streak Card
                          _buildStreakCard(),
                          const SizedBox(height: 16),

                          // Weekly Reminder Card
                          _buildReminderCard(),
                          const SizedBox(height: 16),

                          // Sadaqah Tracker Button
                          _buildTrackerButton(),
                          const SizedBox(height: 16),

                          // Ehsan Platform Button
                          _buildEhsanButton(),
                          const SizedBox(height: 24),

                          // Hadith Quote
                          _buildHadithCard(),
                          const SizedBox(height: 40),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHadithCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            '❝ ما نقص مالٌ من صدقةٍ ❞',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1B4B5A),
              height: 1.6,
              fontFamily: _isArabic ? null : 'Arial',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B4B5A), Color(0xFF2D6A7A)],
        ),
        borderRadius: BorderRadius.circular(20),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department,
                        color: Colors.orange,
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$_currentStreak',
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _currentStreak == 1
                            ? _tr('يوم', 'day')
                            : _tr('أيام', 'days'),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _tr('سلسلة العطاء اليومية', 'Daily Giving Streak'),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _hasLoggedThisWeek
                      ? Colors.green.withValues(alpha: 0.2)
                      : Colors.orange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _hasLoggedThisWeek
                          ? Icons.check_circle
                          : Icons.access_time,
                      color: _hasLoggedThisWeek ? Colors.green : Colors.orange,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _hasLoggedThisWeek
                          ? _tr('تم اليوم ✓', 'Done today')
                          : _tr('اليوم', 'Today'),
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            _hasLoggedThisWeek ? Colors.green : Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _showLogDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1B4B5A),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_circle_outline, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        _tr('سجّل صدقتك', 'Log Sadaqah'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B4B5A).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_active,
                  color: Color(0xFF1B4B5A),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('التذكير اليومي', 'Daily Reminder'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isReminderEnabled
                          ? '${_tr('يومياً الساعة', 'Daily at')} ${_getLocalizedTime(_reminderTime)}'
                          : _tr('غير مفعّل', 'Disabled'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _isReminderEnabled,
                onChanged: _toggleReminder,
                activeTrackColor: const Color(0xFF1B4B5A),
              ),
            ],
          ),
          if (_isReminderEnabled) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _editReminder,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1B4B5A),
                  side: const BorderSide(color: Color(0xFF1B4B5A)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  _tr('تعديل موعد التذكير', 'Edit Reminder Time'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrackerButton() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SadaqahTrackerScreen(),
            ),
          );
          _loadSettings();
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D6A7A).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.insert_chart_outlined,
                  color: Color(0xFF2D6A7A),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('سجل الصدقات', 'Sadaqah Tracker'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$_totalDonations ${_tr('تبرع مسجّل', 'donations logged')}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey[400],
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEhsanButton() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () async {
          final Uri url = Uri.parse('https://ehsan.sa/');
          if (await canLaunchUrl(url)) {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.volunteer_activism,
                  color: Colors.green,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('منصة إحسان', 'Ehsan Platform'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _tr('تبرع عبر منصة إحسان', 'Donate via Ehsan platform'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.open_in_new,
                color: Colors.grey[400],
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Donation Type Button Widget
class _DonationTypeButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _DonationTypeButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(icon, color: color, size: 36),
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
                  color: color.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom painter for the Sunbula (wheat) icon
class SunbulaPainter extends CustomPainter {
  final Color color;

  SunbulaPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final centerX = size.width / 2;

    // Draw the stem
    canvas.drawLine(
      Offset(centerX, size.height * 0.35),
      Offset(centerX, size.height),
      strokePaint,
    );

    // Draw leaves on the stem
    final leafPath1 = Path()
      ..moveTo(centerX, size.height * 0.65)
      ..quadraticBezierTo(
        centerX - size.width * 0.25,
        size.height * 0.55,
        centerX - size.width * 0.2,
        size.height * 0.50,
      );
    canvas.drawPath(leafPath1, strokePaint);

    final leafPath2 = Path()
      ..moveTo(centerX, size.height * 0.65)
      ..quadraticBezierTo(
        centerX + size.width * 0.25,
        size.height * 0.55,
        centerX + size.width * 0.2,
        size.height * 0.50,
      );
    canvas.drawPath(leafPath2, strokePaint);

    // Draw wheat grains (5 grains in a pattern)
    final grainWidth = size.width * 0.28;
    final grainHeight = size.height * 0.22;

    // Center grain (top)
    _drawGrain(
        canvas, paint, centerX, size.height * 0.08, grainWidth, grainHeight);

    // Left grains
    _drawGrain(canvas, paint, centerX - size.width * 0.35, size.height * 0.15,
        grainWidth, grainHeight,
        angle: -0.3);
    _drawGrain(canvas, paint, centerX - size.width * 0.28, size.height * 0.28,
        grainWidth, grainHeight,
        angle: -0.2);

    // Right grains
    _drawGrain(canvas, paint, centerX + size.width * 0.35, size.height * 0.15,
        grainWidth, grainHeight,
        angle: 0.3);
    _drawGrain(canvas, paint, centerX + size.width * 0.28, size.height * 0.28,
        grainWidth, grainHeight,
        angle: 0.2);
  }

  void _drawGrain(Canvas canvas, Paint paint, double x, double y, double width,
      double height,
      {double angle = 0}) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle);

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: width, height: height),
      Radius.circular(width / 2),
    );
    canvas.drawRRect(rect, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
