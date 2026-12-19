import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:link_savw_chat/core/localization/locale_keys.g.dart';
import 'package:link_savw_chat/core/utils/colors.dart';

import '../utils/reminder_delay_formatter.dart';
import 'notification_delay_sheet_body.dart';

class NotificationDelaySheet extends StatefulWidget {
  final Duration initialDelay;

  const NotificationDelaySheet({super.key, required this.initialDelay});

  static Future<Duration?> show(BuildContext context, {required Duration initialDelay}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return showModalBottomSheet<Duration>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => NotificationDelaySheet(initialDelay: initialDelay),
    );
  }

  @override
  State<NotificationDelaySheet> createState() => _NotificationDelaySheetState();
}

class _NotificationDelaySheetState extends State<NotificationDelaySheet> {
  late final TextEditingController _controller;
  late ReminderDelayUnit _unit;
  late Duration _selectedDelay;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final parts = decomposeReminderDelay(widget.initialDelay);
    _unit = parts.unit;
    _controller = TextEditingController(text: '${parts.value}');
    _selectedDelay = widget.initialDelay;
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  void _selectPreset(Duration preset) {
    final parts = decomposeReminderDelay(preset);
    setState(() { _selectedDelay = preset; _unit = parts.unit; _controller.text = '${parts.value}'; _errorText = null; });
  }

  void _onValueChanged(String raw) {
    final parsed = int.tryParse(raw.trim());
    setState(() {
      if (parsed == null || parsed < 1) {
        _errorText = LocaleKeys.invalidDuration.tr();
      } else {
        _errorText = null;
        _selectedDelay = composeReminderDelay(parsed, _unit);
      }
    });
  }

  void _onUnitChanged(ReminderDelayUnit unit) {
    final parsed = int.tryParse(_controller.text.trim());
    setState(() {
      _unit = unit;
      if (parsed != null && parsed >= 1) {
        _errorText = null;
        _selectedDelay = composeReminderDelay(parsed, unit);
      }
    });
  }

  void _apply() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed < 1) {
      setState(() => _errorText = LocaleKeys.invalidDuration.tr());
      return;
    }
    Navigator.of(context).pop(composeReminderDelay(parsed, _unit));
  }

  @override
  Widget build(BuildContext context) {
    return NotificationDelaySheetBody(
      selectedDelay: _selectedDelay, controller: _controller, unit: _unit,
      errorText: _errorText, onPresetTap: _selectPreset, onValueChanged: _onValueChanged,
      onUnitChanged: _onUnitChanged, onApply: _apply,
    );
  }
}
