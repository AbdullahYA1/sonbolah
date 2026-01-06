import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../l10n/locale_provider.dart';

class EditReminderScreen extends StatefulWidget {
  final String initialDay;
  final String initialTime;
  final bool initialActive;

  const EditReminderScreen({
    super.key,
    required this.initialDay,
    required this.initialTime,
    required this.initialActive,
  });

  @override
  State<EditReminderScreen> createState() => _EditReminderScreenState();
}

class _EditReminderScreenState extends State<EditReminderScreen> {
  late bool _isActive;
  late int _selectedHour;
  late int _selectedMinute;
  late bool _isPM;

  bool get _isArabic => LocaleProvider().isArabic;

  String _tr(String ar, String en) => _isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _isActive = widget.initialActive;
    _parseInitialTime();
  }

  void _parseInitialTime() {
    // Parse time like "9:00 ص" or "9:00 AM"
    final time = widget.initialTime;
    final parts = time.split(':');
    _selectedHour = int.tryParse(parts[0]) ?? 9;

    if (parts.length > 1) {
      final minutePart = parts[1].split(' ')[0];
      _selectedMinute = int.tryParse(minutePart) ?? 0;
      _isPM = time.contains('م') || time.contains('PM');
    } else {
      _selectedMinute = 0;
      _isPM = false;
    }
  }

  String _formatTime() {
    final hourStr = _selectedHour.toString();
    final minuteStr = _selectedMinute.toString().padLeft(2, '0');
    final period = _isPM ? (_isArabic ? 'م' : 'PM') : (_isArabic ? 'ص' : 'AM');
    return '$hourStr:$minuteStr $period';
  }

  void _save() {
    Navigator.pop(context, {
      'active': _isActive,
      'day': widget.initialDay, // Keep the same day for compatibility
      'time': _formatTime(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F0),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1B4B5A)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            _tr('تعديل التذكير', 'Edit Reminder'),
            style: const TextStyle(
              color: Color(0xFF1B4B5A),
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          actions: [
            TextButton(
              onPressed: _save,
              child: Text(
                _tr('حفظ', 'Save'),
                style: const TextStyle(
                  color: Color(0xFF1B4B5A),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Active Toggle
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _tr('التذكير اليومي', 'Daily Reminder'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B4B5A),
                        ),
                      ),
                      CupertinoSwitch(
                        value: _isActive,
                        onChanged: (value) => setState(() => _isActive = value),
                        activeTrackColor: const Color(0xFF1B4B5A),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Time Picker Section
                if (_isActive) ...[
                  Text(
                    _tr('اختر وقت التذكير اليومي',
                        'Select Daily Reminder Time'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1B4B5A),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Time Picker
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Hour Picker
                        _buildPickerColumn(
                          value: _selectedHour,
                          min: 1,
                          max: 12,
                          onChanged: (val) =>
                              setState(() => _selectedHour = val),
                          label: _tr('ساعة', 'Hour'),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          ':',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B4B5A),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Minute Picker
                        _buildPickerColumn(
                          value: _selectedMinute,
                          min: 0,
                          max: 59,
                          onChanged: (val) =>
                              setState(() => _selectedMinute = val),
                          label: _tr('دقيقة', 'Min'),
                          padZero: true,
                        ),
                        const SizedBox(width: 16),
                        // AM/PM Picker
                        _buildAmPmPicker(),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPickerColumn({
    required int value,
    required int min,
    required int max,
    required Function(int) onChanged,
    required String label,
    bool padZero = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B8A94),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 70,
          height: 120,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListWheelScrollView.useDelegate(
            controller: FixedExtentScrollController(
              initialItem: value - min,
            ),
            itemExtent: 40,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (index) => onChanged(index + min),
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: max - min + 1,
              builder: (context, index) {
                final itemValue = index + min;
                final isSelected = itemValue == value;
                return Center(
                  child: Text(
                    padZero
                        ? itemValue.toString().padLeft(2, '0')
                        : itemValue.toString(),
                    style: TextStyle(
                      fontSize: isSelected ? 24 : 18,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected
                          ? const Color(0xFF1B4B5A)
                          : const Color(0xFF6B8A94),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmPmPicker() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _tr('الفترة', 'Period'),
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B8A94),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => setState(() => _isPM = false),
                child: Container(
                  width: 60,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: !_isPM
                        ? const Color(0xFF1B4B5A)
                        : const Color(0xFFF5F5F0),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _isArabic ? 'ص' : 'AM',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: !_isPM ? Colors.white : const Color(0xFF6B8A94),
                      ),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _isPM = true),
                child: Container(
                  width: 60,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: _isPM
                        ? const Color(0xFF1B4B5A)
                        : const Color(0xFFF5F5F0),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(12),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      _isArabic ? 'م' : 'PM',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _isPM ? Colors.white : const Color(0xFF6B8A94),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
