import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../l10n/locale_provider.dart';

class EditNameScreen extends StatefulWidget {
  const EditNameScreen({super.key});

  @override
  State<EditNameScreen> createState() => _EditNameScreenState();
}

class _EditNameScreenState extends State<EditNameScreen> {
  final TextEditingController _nameController = TextEditingController();
  final StorageService _storage = StorageService();
  final NotificationService _notificationService = NotificationService();
  bool _isLoading = false;

  // Localization helper
  bool get _isArabic => LocaleProvider().isArabic;
  String _tr(String ar, String en) => _isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _loadCurrentName();
  }

  void _loadCurrentName() {
    final currentName = _storage.getUserName();
    if (currentName != null) {
      _nameController.text = currentName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isLoading = true);

    await _storage.saveUserName(name);

    // Reschedule notification with new name
    if (_storage.isReminderActive()) {
      final time = _storage.getReminderTime();

      final parts = time.split(':');
      final hourPart = int.tryParse(parts[0]) ?? 9;
      final isPM = time.contains('م') || time.contains('PM');
      final hour24 = isPM && hourPart != 12
          ? hourPart + 12
          : (!isPM && hourPart == 12 ? 0 : hourPart);
      final minute = int.tryParse(parts[1].split(' ')[0]) ?? 0;

      await _notificationService.scheduleDailySadaqahReminder(
        hour: hour24,
        minute: minute,
      );
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1B4B5A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _tr('تعديل الاسم', 'Edit Name'),
          style: const TextStyle(
            color: Color(0xFF1B4B5A),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Icon
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B4B5A).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: Color(0xFF1B4B5A),
                    size: 48,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Label
              Text(
                _tr('اسمك', 'Your Name'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1B4B5A),
                ),
              ),

              const SizedBox(height: 12),

              // Name Input Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _nameController,
                  textAlign: _isArabic ? TextAlign.right : TextAlign.left,
                  textDirection:
                      _isArabic ? TextDirection.rtl : TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF1B4B5A),
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: _tr('اكتب اسمك هنا', 'Enter your name'),
                    hintStyle: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                  ),
                  onSubmitted: (_) => _saveName(),
                ),
              ),

              const SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveName,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B4B5A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          _tr('حفظ', 'Save'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
